import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_data_provider.dart';
import '../../models/supplier.dart';

class SupplierFormScreen extends StatefulWidget {
  const SupplierFormScreen({super.key, this.supplierId});

  final String? supplierId;

  @override
  State<SupplierFormScreen> createState() => _SupplierFormScreenState();
}

class _SupplierFormScreenState extends State<SupplierFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _phoneController = TextEditingController();
  final _productsController = TextEditingController();
  final _ratingController = TextEditingController(text: '4.0');
  final _latController = TextEditingController(
    text: AppConstants.defaultLatitude.toString(),
  );
  final _lngController = TextEditingController(
    text: AppConstants.defaultLongitude.toString(),
  );

  String _district = AppConstants.districts.first;
  bool _isOpen = true;
  bool _isSaving = false;
  bool _loaded = false;

  bool get _isEditing => widget.supplierId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded && _isEditing) {
      final suppliers = context.read<AppDataProvider>().suppliers;
      final supplier = suppliers.where((s) => s.id == widget.supplierId).firstOrNull;
      if (supplier != null) _load(supplier);
      _loaded = true;
    }
  }

  void _load(Supplier s) {
    _nameController.text = s.name;
    _locationController.text = s.location;
    _phoneController.text = s.phone;
    _productsController.text = s.products.join(', ');
    _ratingController.text = s.rating.toString();
    _latController.text = s.latitude.toString();
    _lngController.text = s.longitude.toString();
    _district = s.district;
    _isOpen = s.isOpen;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _phoneController.dispose();
    _productsController.dispose();
    _ratingController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final supplier = Supplier(
      id: widget.supplierId ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      district: _district,
      latitude: double.parse(_latController.text),
      longitude: double.parse(_lngController.text),
      distanceKm: 0,
      rating: double.parse(_ratingController.text),
      products: _productsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      phone: _phoneController.text.trim(),
      isOpen: _isOpen,
    );

    await context
        .read<AppDataProvider>()
        .saveSupplier(supplier, isEditing: _isEditing);

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Supplier updated in SQLite' : 'Supplier saved to SQLite',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Supplier' : 'Add Supplier'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Supplier Name',
                prefixIcon: Icon(Icons.storefront),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location / Address',
                prefixIcon: Icon(Icons.place_outlined),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _district,
              decoration: const InputDecoration(
                labelText: 'District',
                prefixIcon: Icon(Icons.map_outlined),
              ),
              items: AppConstants.districts
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) => setState(() => _district = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _productsController,
              decoration: const InputDecoration(
                labelText: 'Products (comma-separated)',
                hintText: 'Hybrid Seeds, Fertilizer, Herbicide',
              ),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Latitude'),
                    validator: (v) =>
                        double.tryParse(v ?? '') == null ? 'Invalid' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _lngController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Longitude'),
                    validator: (v) =>
                        double.tryParse(v ?? '') == null ? 'Invalid' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ratingController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Rating (0–5)',
                prefixIcon: Icon(Icons.star_outline),
              ),
              validator: (v) {
                final n = double.tryParse(v ?? '');
                if (n == null || n < 0 || n > 5) return 'Enter 0–5';
                return null;
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Open now'),
              value: _isOpen,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => setState(() => _isOpen = v),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_isEditing ? 'Update Supplier' : 'Save Supplier'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

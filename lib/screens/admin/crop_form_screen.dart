import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_data_provider.dart';
import '../../models/crop.dart';

class CropFormScreen extends StatefulWidget {
  const CropFormScreen({super.key, this.cropId});

  final String? cropId;

  @override
  State<CropFormScreen> createState() => _CropFormScreenState();
}

class _CropFormScreenState extends State<CropFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _rainfallController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _seasonController = TextEditingController();
  final _inputsController = TextEditingController();

  String _category = 'Cereals';
  String _emoji = '🌽';
  final Set<String> _selectedSoils = {};
  final Set<String> _selectedDistricts = {};
  bool _isSaving = false;
  bool _loaded = false;

  static const categories = ['Cereals', 'Cash Crops', 'Vegetables', 'Legumes'];
  static const emojis = ['🌽', '🍃', '🍅', '🥜', '🌾', '🥬', '🫘', '🍆'];

  bool get _isEditing => widget.cropId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded && _isEditing) {
      final crop = context.read<AppDataProvider>().getCropById(widget.cropId!);
      if (crop != null) _loadCrop(crop);
      _loaded = true;
    }
  }

  void _loadCrop(Crop crop) {
    _nameController.text = crop.name;
    _descriptionController.text = crop.description;
    _rainfallController.text = crop.rainfall;
    _temperatureController.text = crop.temperature;
    _seasonController.text = crop.growingSeason;
    _inputsController.text = crop.requiredInputs.join(', ');
    _category = crop.category;
    _emoji = crop.imageEmoji;
    _selectedSoils.addAll(crop.soilTypes);
    _selectedDistricts.addAll(crop.suitableDistricts);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _rainfallController.dispose();
    _temperatureController.dispose();
    _seasonController.dispose();
    _inputsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSoils.isEmpty || _selectedDistricts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one soil type and district')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final crop = Crop(
      id: widget.cropId ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      category: _category,
      description: _descriptionController.text.trim(),
      imageEmoji: _emoji,
      soilTypes: _selectedSoils.toList(),
      rainfall: _rainfallController.text.trim(),
      temperature: _temperatureController.text.trim(),
      growingSeason: _seasonController.text.trim(),
      requiredInputs: _inputsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      suitableDistricts: _selectedDistricts.toList(),
    );

    await context.read<AppDataProvider>().saveCrop(crop, isEditing: _isEditing);

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Crop updated in SQLite' : 'Crop saved to SQLite',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Crop' : 'Add New Crop'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Crop Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Crop Name',
                hintText: 'e.g. Maize',
              ),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),
            Text('Icon', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: emojis.map((e) {
                final selected = _emoji == e;
                return GestureDetector(
                  onTap: () => setState(() => _emoji = e),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? AppColors.primary : Colors.transparent,
                      ),
                    ),
                    child: Text(e, style: const TextStyle(fontSize: 24)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            Text(
              'Suitability Conditions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _rainfallController,
              decoration: const InputDecoration(labelText: 'Rainfall Requirements'),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _temperatureController,
              decoration: const InputDecoration(labelText: 'Temperature Range'),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _seasonController,
              decoration: const InputDecoration(labelText: 'Growing Season'),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Text('Soil Types', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.soilTypes.map((soil) {
                final selected = _selectedSoils.contains(soil);
                return FilterChip(
                  label: Text(soil),
                  selected: selected,
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _selectedSoils.add(soil);
                      } else {
                        _selectedSoils.remove(soil);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text('Suitable Districts', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.districts.map((district) {
                final selected = _selectedDistricts.contains(district);
                return FilterChip(
                  label: Text(district),
                  selected: selected,
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _selectedDistricts.add(district);
                      } else {
                        _selectedDistricts.remove(district);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text(
              'Required Inputs',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _inputsController,
              decoration: const InputDecoration(
                labelText: 'Inputs (comma-separated)',
                hintText: 'Hybrid Seeds, Compound D Fertilizer, Herbicide',
              ),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 32),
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
                    : Text(_isEditing ? 'Update Crop' : 'Save Crop'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

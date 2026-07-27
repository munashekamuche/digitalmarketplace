import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_data_provider.dart';
import '../../models/farm.dart';
import '../../services/location_service.dart';
import '../../widgets/app_map.dart';

class FarmRegistrationScreen extends StatefulWidget {
  const FarmRegistrationScreen({super.key});

  @override
  State<FarmRegistrationScreen> createState() => _FarmRegistrationScreenState();
}

class _FarmRegistrationScreenState extends State<FarmRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _sizeController = TextEditingController();

  late String _district;
  late String _soilType;
  double _latitude = AppConstants.defaultLatitude;
  double _longitude = AppConstants.defaultLongitude;
  bool _locationCaptured = false;
  bool _isSaving = false;
  bool _isCapturing = false;
  String? _farmId;
  bool _loaded = false;
  String? _gpsError;

  @override
  void initState() {
    super.initState();
    _district = AppConstants.districts.first;
    _soilType = AppConstants.soilTypes.first;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final existing = context.read<AppDataProvider>().farm;
    if (existing != null) {
      _farmId = existing.id;
      _nameController.text = existing.name;
      _sizeController.text = existing.sizeHectares.toString();
      _district = existing.district;
      _soilType = existing.soilType;
      _latitude = existing.latitude;
      _longitude = existing.longitude;
      _locationCaptured = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sizeController.dispose();
    super.dispose();
  }

  Future<void> _captureLocation() async {
    setState(() {
      _isCapturing = true;
      _gpsError = null;
    });
    try {
      final position = await LocationService.instance.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationCaptured = true;
        _isCapturing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('GPS location captured from device'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isCapturing = false;
        _gpsError = e.toString().replaceFirst('Exception: ', '');
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_gpsError!),
          backgroundColor: AppColors.error,
          action: SnackBarAction(
            label: 'Use default',
            textColor: Colors.white,
            onPressed: () {
              setState(() {
                _latitude = AppConstants.defaultLatitude;
                _longitude = AppConstants.defaultLongitude;
                _locationCaptured = true;
                _gpsError = null;
              });
            },
          ),
        ),
      );
    }
  }

  Future<void> _saveFarm() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_locationCaptured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please capture your farm GPS location first')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final farm = Farm(
      id: _farmId ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      district: _district,
      latitude: _latitude,
      longitude: _longitude,
      sizeHectares: double.parse(_sizeController.text),
      soilType: _soilType,
      registeredAt: DateTime.now(),
    );

    await context.read<AppDataProvider>().saveFarm(farm);

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Farm saved to local database'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasFarm = context.watch<AppDataProvider>().farm != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(hasFarm ? 'Edit Farm' : 'Register Farm'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Capture your real GPS location so AI recommendations and nearby suppliers use your farm position.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppMap(
              centerLat: _latitude,
              centerLng: _longitude,
              height: 200,
              zoom: 13,
              label: _locationCaptured
                  ? '${_latitude.toStringAsFixed(5)}, ${_longitude.toStringAsFixed(5)}'
                  : 'Capture GPS to place your farm on the map',
              points: _locationCaptured
                  ? [
                      AppMapPoint(
                        latitude: _latitude,
                        longitude: _longitude,
                        label: 'Farm',
                      ),
                    ]
                  : const [],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isCapturing ? null : _captureLocation,
                icon: _isCapturing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.gps_fixed),
                label: Text(
                  _isCapturing
                      ? 'Getting GPS…'
                      : _locationCaptured
                          ? 'Re-capture GPS Location'
                          : 'Capture GPS Location',
                ),
              ),
            ),
            if (_gpsError != null) ...[
              const SizedBox(height: 8),
              Text(
                _gpsError!,
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ],
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Farm Name',
                hintText: 'e.g. Mukwati Family Farm',
                prefixIcon: Icon(Icons.home_work_outlined),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter farm name' : null,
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
            DropdownButtonFormField<String>(
              initialValue: _soilType,
              decoration: const InputDecoration(
                labelText: 'Soil Type',
                prefixIcon: Icon(Icons.landscape_outlined),
              ),
              items: AppConstants.soilTypes
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _soilType = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sizeController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Farm Size (hectares)',
                hintText: 'e.g. 3.5',
                prefixIcon: Icon(Icons.square_foot_outlined),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter farm size';
                if (double.tryParse(v) == null) return 'Enter a valid number';
                return null;
              },
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveFarm,
                child: _isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save Farm Location'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

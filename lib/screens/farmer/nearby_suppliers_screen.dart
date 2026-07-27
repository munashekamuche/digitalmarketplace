import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_data_provider.dart';
import '../../models/supplier.dart';
import '../../widgets/app_map.dart';
import '../../widgets/supplier_card.dart';

class NearbySuppliersScreen extends StatefulWidget {
  const NearbySuppliersScreen({super.key, this.cropId});

  final String? cropId;

  @override
  State<NearbySuppliersScreen> createState() => _NearbySuppliersScreenState();
}

class _NearbySuppliersScreenState extends State<NearbySuppliersScreen> {
  List<Supplier> _suppliers = [];
  bool _loading = true;
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = context.read<AppDataProvider>();
    final crop = widget.cropId != null ? data.getCropById(widget.cropId!) : null;
    final suppliers = await data.getSuppliersForCrop(crop);
    if (mounted) {
      setState(() {
        _suppliers = suppliers;
        _loading = false;
      });
    }
  }

  List<Supplier> get _filtered {
    if (_filter == 'All') return _suppliers;
    return _suppliers
        .where(
          (s) => s.products.any(
            (p) => p.toLowerCase().contains(_filter.toLowerCase()),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final crop =
        widget.cropId != null ? data.getCropById(widget.cropId!) : null;
    final farm = data.farm;
    final filtered = _filtered;

    final mapPoints = <AppMapPoint>[
      if (farm != null)
        AppMapPoint(
          latitude: farm.latitude,
          longitude: farm.longitude,
          label: 'Farm',
          color: AppColors.primary,
          icon: Icons.agriculture,
        ),
      ...filtered.take(8).map(
            (s) => AppMapPoint(
              latitude: s.latitude,
              longitude: s.longitude,
              label: s.name,
              color: AppColors.secondary,
              icon: Icons.store,
            ),
          ),
    ];

    final centerLat = farm?.latitude ??
        (filtered.isNotEmpty
            ? filtered.first.latitude
            : AppConstants.defaultLatitude);
    final centerLng = farm?.longitude ??
        (filtered.isNotEmpty
            ? filtered.first.longitude
            : AppConstants.defaultLongitude);

    return Scaffold(
      appBar: AppBar(
        title: Text(crop != null ? 'Suppliers for ${crop.name}' : 'Nearby Suppliers'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: AppMap(
                    height: 180,
                    centerLat: centerLat,
                    centerLng: centerLng,
                    zoom: 9,
                    label: farm != null
                        ? 'Suppliers near ${farm.name}'
                        : 'All suppliers (register farm for distances)',
                    points: mapPoints,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _FilterChip(
                          label: 'All',
                          selected: _filter == 'All',
                          onTap: () => setState(() => _filter = 'All'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _FilterChip(
                          label: 'Seeds',
                          selected: _filter == 'Seeds',
                          onTap: () => setState(() => _filter = 'Seeds'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _FilterChip(
                          label: 'Fertilizer',
                          selected: _filter == 'Fertilizer',
                          onTap: () => setState(() => _filter = 'Fertilizer'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${filtered.length} suppliers found',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(child: Text('No suppliers match this filter'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return SupplierCard(
                              supplier: filtered[index],
                              highlightProducts: crop?.requiredInputs,
                              showActions: true,
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey.shade200,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_data_provider.dart';
import '../../models/supplier.dart';
import '../../widgets/supplier_card.dart';

class CropDetailScreen extends StatefulWidget {
  const CropDetailScreen({super.key, required this.cropId});

  final String cropId;

  @override
  State<CropDetailScreen> createState() => _CropDetailScreenState();
}

class _CropDetailScreenState extends State<CropDetailScreen> {
  List<Supplier> _suppliers = [];
  bool _loadingSuppliers = true;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  Future<void> _loadSuppliers() async {
    final data = context.read<AppDataProvider>();
    final crop = data.getCropById(widget.cropId);
    final suppliers = await data.getSuppliersForCrop(crop);
    if (mounted) {
      setState(() {
        _suppliers = suppliers;
        _loadingSuppliers = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final crop = data.getCropById(widget.cropId);

    if (crop == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Crop Not Found')),
        body: const Center(child: Text('This crop could not be found.')),
      );
    }

    final farm = data.farm;
    var suitability = 65;
    if (farm != null) {
      if (crop.suitableDistricts.contains(farm.district)) suitability += 20;
      if (crop.soilTypes.contains(farm.soilType)) suitability += 15;
    }
    suitability = suitability.clamp(0, 100);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.primaryLight, AppColors.primaryDark],
                  ),
                ),
                child: Center(
                  child: Text(crop.imageEmoji, style: const TextStyle(fontSize: 80)),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              crop.name,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                crop.category,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _SuitabilityCircle(score: suitability),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    crop.description,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                  ),
                  const SizedBox(height: 24),
                  _InfoSection(
                    title: 'Growing Requirements',
                    items: [
                      _InfoItem(Icons.water_drop, 'Rainfall', crop.rainfall),
                      _InfoItem(Icons.thermostat, 'Temperature', crop.temperature),
                      _InfoItem(Icons.calendar_month, 'Season', crop.growingSeason),
                      _InfoItem(Icons.landscape, 'Soil Types', crop.soilTypes.join(', ')),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _InfoSection(
                    title: 'Suitable Districts',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: crop.suitableDistricts.map((d) {
                        final isMatch = farm?.district == d;
                        return Chip(
                          label: Text(d),
                          backgroundColor: isMatch
                              ? AppColors.primary.withValues(alpha: 0.15)
                              : AppColors.surfaceVariant,
                          labelStyle: TextStyle(
                            color: isMatch ? AppColors.primary : AppColors.textSecondary,
                            fontWeight: isMatch ? FontWeight.w600 : FontWeight.normal,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _InfoSection(
                    title: 'Required Inputs',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: crop.requiredInputs.map((input) {
                        return Chip(
                          avatar: const Icon(Icons.shopping_bag_outlined, size: 16),
                          label: Text(input),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => context.push(
                        '/farmer/suppliers?cropId=${crop.id}',
                      ),
                      icon: const Icon(Icons.store),
                      label: Text(
                        _loadingSuppliers
                            ? 'Find Suppliers'
                            : 'Find Suppliers (${_suppliers.length})',
                      ),
                    ),
                  ),
                  if (!_loadingSuppliers && _suppliers.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Text(
                      'Nearby Suppliers',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),
                    ..._suppliers.take(2).map(
                          (s) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: SupplierCard(
                              supplier: s,
                              highlightProducts: crop.requiredInputs,
                              showActions: true,
                            ),
                          ),
                        ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuitabilityCircle extends StatelessWidget {
  const _SuitabilityCircle({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final color = score >= 80
        ? AppColors.success
        : score >= 60
            ? AppColors.warning
            : AppColors.error;
    final label = score >= 80
        ? 'Highly Suitable'
        : score >= 60
            ? 'Moderately Suitable'
            : 'Low Suitability';

    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color, width: 3),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$score%',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label.split(' ').first,
            style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({
    required this.title,
    this.items,
    this.child,
  });

  final String title;
  final List<_InfoItem>? items;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          if (items != null)
            ...items!.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: item,
              ),
            )
          else
            ?child,
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

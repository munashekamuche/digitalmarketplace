import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_data_provider.dart';
import '../../data/navigation_controller.dart';
import '../../data/settings_provider.dart';
import '../../models/farm.dart';
import '../../widgets/app_map.dart';
import '../../widgets/crop_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';

class FarmerHomeScreen extends StatelessWidget {
  const FarmerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final settings = context.watch<SettingsProvider>();
    final nav = context.read<NavigationController>();
    final farm = data.farm;
    final topCrops = data.getRecommendations().take(3).toList();
    final unread = settings.notificationsEnabled ? data.activity.length : 0;

    if (data.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: data.refresh,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Good morning 👋',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              farm?.name ?? settings.displayName,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Badge(
                        isLabelVisible: unread > 0,
                        label: Text('$unread'),
                        child: IconButton(
                          onPressed: () => context.push('/farmer/notifications'),
                          icon: const Icon(Icons.notifications_outlined),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.grey.shade100),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ContainedHero(
                farm: farm,
                topHighCount: topCrops.where((c) => c.suitabilityScore >= 80).length,
                onRegister: () => context.push('/farmer/register-farm'),
                onViewTips: () => nav.setFarmerTab(2),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: StatCard(
                            icon: Icons.eco,
                            label: 'Crops Available',
                            value: '${data.crops.length}',
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            icon: Icons.storefront,
                            label: 'Nearby Suppliers',
                            value: '${data.suppliers.length}',
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              const SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Quick Actions',
                  subtitle: 'Everything you need in one place',
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.search,
                          label: 'Search Crops',
                          color: AppColors.primary,
                          onTap: () => nav.setFarmerTab(1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.add_location_alt,
                          label: 'Map Farm',
                          color: AppColors.secondary,
                          onTap: () => context.push('/farmer/register-farm'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.store,
                          label: 'Suppliers',
                          color: AppColors.mapOverlay,
                          onTap: () => context.push('/farmer/suppliers'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (farm != null) ...[
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Your Farm Location',
                    actionLabel: 'Edit',
                    onAction: () => context.push('/farmer/register-farm'),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: AppMap(
                      centerLat: farm.latitude,
                      centerLng: farm.longitude,
                      height: 180,
                      zoom: 13,
                      label: '${farm.name} • ${farm.district}',
                      points: [
                        AppMapPoint(
                          latitude: farm.latitude,
                          longitude: farm.longitude,
                          label: farm.name,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Top Recommendations',
                  actionLabel: 'See all',
                  onAction: () => nav.setFarmerTab(2),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList.separated(
                  itemCount: topCrops.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final crop = topCrops[index];
                    return CropCard(
                      crop: crop,
                      showScore: true,
                      onTap: () => context.push('/farmer/crop/${crop.id}'),
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Text(
                    AppConstants.province,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ContainedHero extends StatelessWidget {
  const ContainedHero({
    super.key,
    required this.farm,
    required this.topHighCount,
    required this.onRegister,
    required this.onViewTips,
  });

  final Farm? farm;
  final int topHighCount;
  final VoidCallback onRegister;
  final VoidCallback onViewTips;

  @override
  Widget build(BuildContext context) {
    return ContainedHeroBody(
      farm: farm,
      topHighCount: topHighCount,
      onRegister: onRegister,
      onViewTips: onViewTips,
    );
  }
}

class ContainedHeroBody extends StatelessWidget {
  const ContainedHeroBody({
    super.key,
    required this.farm,
    required this.topHighCount,
    required this.onRegister,
    required this.onViewTips,
  });

  final Farm? farm;
  final int topHighCount;
  final VoidCallback onRegister;
  final VoidCallback onViewTips;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primaryDark, AppColors.primary],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, color: AppColors.accent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'AI Crop Insights',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                farm == null
                    ? 'Register your farm to unlock personalised AI crop recommendations.'
                    : 'Based on your farm in ${farm!.district} with ${farm!.soilType} soil, we found $topHighCount highly suitable crops.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              if (farm == null)
                OutlinedButton(
                  onPressed: onRegister,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                  ),
                  child: const Text('Register Farm'),
                )
              else
                TextButton(
                  onPressed: onViewTips,
                  style: TextButton.styleFrom(foregroundColor: AppColors.accent),
                  child: const Text('View Recommendations →'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

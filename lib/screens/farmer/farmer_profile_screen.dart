import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_data_provider.dart';
import '../../data/navigation_controller.dart';
import '../../data/settings_provider.dart';
import '../../services/launch_helper.dart';

class FarmerProfileScreen extends StatelessWidget {
  const FarmerProfileScreen({super.key});

  Future<void> _editPhone(BuildContext context) async {
    final settings = context.read<SettingsProvider>();
    final controller = TextEditingController(text: settings.phone);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Phone Number'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(hintText: '+263 77 …'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty && context.mounted) {
      await settings.setPhone(result);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Phone number updated')),
        );
      }
    }
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
          'Return to role selection? Your farm and crop data will stay on this device.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign Out', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<SettingsProvider>().signOut();
      if (!context.mounted) return;
      context.read<NavigationController>().reset();
      context.go('/role-selection');
    }
  }

  @override
  Widget build(BuildContext context) {
    final farm = context.watch<AppDataProvider>().farm;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => context.push('/farmer/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                  child: const Text('👨‍🌾', style: TextStyle(fontSize: 40)),
                ),
                const SizedBox(height: 12),
                Text(
                  farm?.name ?? settings.displayName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppConstants.province,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _ProfileSection(
            title: 'Farm Information',
            children: [
              _ProfileTile(
                icon: Icons.home_work,
                title: 'Farm Name',
                subtitle: farm?.name ?? 'Not registered',
                onTap: () => context.push('/farmer/register-farm'),
              ),
              _ProfileTile(
                icon: Icons.map,
                title: 'District',
                subtitle: farm?.district ?? '—',
              ),
              _ProfileTile(
                icon: Icons.landscape,
                title: 'Soil Type',
                subtitle: farm?.soilType ?? '—',
              ),
              _ProfileTile(
                icon: Icons.square_foot,
                title: 'Farm Size',
                subtitle: farm != null ? '${farm.sizeHectares} hectares' : '—',
              ),
              _ProfileTile(
                icon: Icons.storage,
                title: 'Data Storage',
                subtitle: 'SQLite local database',
              ),
            ],
          ),
          const SizedBox(height: 20),
          _ProfileSection(
            title: 'Account',
            children: [
              _ProfileTile(
                icon: Icons.phone,
                title: 'Phone Number',
                subtitle: settings.phone,
                onTap: () => _editPhone(context),
                trailing: IconButton(
                  icon: const Icon(Icons.call, color: AppColors.primary, size: 20),
                  onPressed: () => LaunchHelper.callPhone(settings.phone),
                ),
              ),
              _ProfileTile(
                icon: Icons.notifications,
                title: 'Notifications',
                subtitle: settings.notificationsEnabled ? 'Enabled' : 'Disabled',
                onTap: () => context.push('/farmer/notifications'),
              ),
              _ProfileTile(
                icon: Icons.settings_outlined,
                title: 'Settings',
                subtitle: 'Name, phone, preferences',
                onTap: () => context.push('/farmer/settings'),
              ),
              _ProfileTile(
                icon: Icons.help_outline,
                title: 'Help & Support',
                subtitle: 'FAQs and contact',
                onTap: () => context.push('/farmer/help'),
              ),
            ],
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () {
              context.read<NavigationController>().reset();
              context.go('/role-selection');
            },
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Switch Role'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => _signOut(context),
            child: const Text('Sign Out', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 13)),
      trailing: trailing ??
          (onTap != null ? const Icon(Icons.chevron_right, size: 20) : null),
    );
  }
}

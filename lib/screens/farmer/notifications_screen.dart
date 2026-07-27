import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_data_provider.dart';
import '../../data/settings_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(String key) {
    return switch (key) {
      'store' => Icons.store,
      'person_add' => Icons.agriculture,
      _ => Icons.grass,
    };
  }

  String _timeAgo(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    return '${diff.inDays} days ago';
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final activity = context.watch<AppDataProvider>().activity;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          Switch(
            value: settings.notificationsEnabled,
            activeThumbColor: AppColors.primary,
            onChanged: settings.setNotificationsEnabled,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: !settings.notificationsEnabled
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.notifications_off_outlined,
                        size: 56, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'Notifications are off',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Enable the switch above to see farm and marketplace alerts.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : activity.isEmpty
              ? const Center(child: Text('No notifications yet'))
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: activity.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = activity[index];
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: Colors.grey.shade100),
                      ),
                      tileColor: AppColors.surface,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.surfaceVariant,
                        child: Icon(
                          _iconFor(item['icon'] as String? ?? 'grass'),
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        item['title'] as String? ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        _timeAgo(item['created_at'] as String? ?? ''),
                      ),
                    );
                  },
                ),
    );
  }
}

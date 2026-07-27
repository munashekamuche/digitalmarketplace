import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../services/launch_helper.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _FaqTile(
            question: 'How do AI crop recommendations work?',
            answer:
                'AgriMarket scores each crop using your farm district and soil type from SQLite. Matching district adds 30 points and matching soil adds 20. Scores of 80%+ are highly suitable.',
          ),
          _FaqTile(
            question: 'How do I register my farm?',
            answer:
                'Open Profile or Home → Map Farm, tap Capture GPS Location (uses your phone GPS), fill farm details, then Save. Data is stored locally in SQLite.',
          ),
          _FaqTile(
            question: 'How do I find nearby suppliers?',
            answer:
                'Open a crop detail page and tap Find Suppliers, or use Home → Suppliers. Distances are calculated from your registered farm coordinates.',
          ),
          _FaqTile(
            question: 'Where is my data stored?',
            answer:
                'All crops, suppliers, and farm data are stored on this device in an SQLite database. Settings (phone, notifications) use SharedPreferences.',
          ),
          const SizedBox(height: 20),
          Text(
            'Contact',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: AppColors.surfaceVariant,
              child: Icon(Icons.email_outlined, color: AppColors.primary),
            ),
            title: const Text('Email support'),
            subtitle: const Text('support@agrimarket.zw'),
            onTap: () => LaunchHelper.openEmail('support@agrimarket.zw'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: AppColors.surfaceVariant,
              child: Icon(Icons.phone_outlined, color: AppColors.primary),
            ),
            title: const Text('Call support'),
            subtitle: const Text('+263 77 000 1111'),
            onTap: () => LaunchHelper.callPhone('+263770001111'),
          ),
          const SizedBox(height: 24),
          Text(
            '${AppConstants.appName} · ${AppConstants.province}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(
            answer,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }
}

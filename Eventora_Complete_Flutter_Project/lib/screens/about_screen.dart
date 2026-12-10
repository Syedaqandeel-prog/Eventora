import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../utils/decor.dart';
import '../widgets/app_background.dart';
import '../widgets/common_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'About Eventora'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  children: [
                    Center(child: Image.asset(AppAssets.logo, width: 110, height: 110)),
                    const SizedBox(height: 8),
                    const Center(
                      child: Text('Eventora',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.accent)),
                    ),
                    const Center(
                      child: Text('Plan • Organize • Celebrate',
                          style: TextStyle(color: AppColors.textSecondary, letterSpacing: 0.5)),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: Decor.card(radius: 18),
                      child: const Text(
                        'Eventora helps you plan weddings, birthdays, corporate events and parties in one place: '
                        'set a budget and track expenses, manage guests and RSVPs, plan the venue and menu, and '
                        'follow a checklist until the big day.',
                        style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      decoration: Decor.card(radius: 18),
                      child: const Column(
                        children: [
                          _InfoRow('Version', '1.0.0'),
                          Divider(color: Colors.white12, height: 1),
                          _InfoRow('Storage', 'On-device (offline)'),
                          Divider(color: Colors.white12, height: 1),
                          _InfoRow('Built with', 'Flutter & Material 3'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

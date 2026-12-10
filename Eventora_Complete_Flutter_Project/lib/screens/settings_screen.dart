import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../utils/decor.dart';
import '../widgets/app_background.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    Widget switchRow(IconData icon, String title, String sub, bool value, ValueChanged<bool> onChanged) {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: Decor.card(radius: 14),
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Icon(icon, color: AppColors.secondary),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
          subtitle: Text(sub, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          value: value,
          activeThumbColor: AppColors.secondary,
          activeTrackColor: AppColors.primary,
          onChanged: onChanged,
        ),
      );
    }

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Settings'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    const SectionTitle('Preferences'),
                    switchRow(Icons.notifications_rounded, 'In-app notifications',
                        'Show reminders about your events', auth.notificationsEnabled,
                        (v) => context.read<AuthProvider>().setNotifications(v)),
                    switchRow(Icons.event_available_rounded, 'Date reminders',
                        'Remind me when an event is within 30 days', auth.remindersEnabled,
                        (v) => context.read<AuthProvider>().setReminders(v)),
                    const SizedBox(height: 12),
                    const SectionTitle('Data'),
                    MenuRow(
                      icon: Icons.delete_sweep_rounded,
                      iconColor: AppColors.danger,
                      title: 'Delete all events',
                      subtitle: 'Removes every event, expense, guest and task',
                      onTap: () async {
                        final ok = await confirmDelete(context,
                            title: 'Delete all events?', message: 'This cannot be undone.');
                        if (ok && context.mounted) {
                          await context.read<EventProvider>().clearEvents();
                          if (context.mounted) showMessage(context, 'All events deleted');
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'All data is stored locally on this device.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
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

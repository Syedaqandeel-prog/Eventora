import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../utils/decor.dart';
import '../utils/navigation.dart';
import '../utils/reminders.dart';
import '../widgets/app_background.dart';
import '../widgets/common_widgets.dart';
import 'settings_screen.dart';

/// In-app reminders generated from the user's event data.
/// (These are not OS push notifications.)
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.showBack});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final events = context.watch<EventProvider>().events;
    final items = auth.notificationsEnabled
        ? buildReminders(events, includeDateReminders: auth.remindersEnabled)
        : <Reminder>[];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ScreenHeader(title: 'Notifications', showBack: showBack),
              Expanded(
                child: !auth.notificationsEnabled
                    ? EmptyState(
                        icon: Icons.notifications_off_rounded,
                        title: 'Notifications are off',
                        message: 'Turn them on in Settings to see reminders for your events.',
                        action: TextButton(
                          onPressed: () => Navigator.of(context)
                              .push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
                          child: const Text('Open Settings'),
                        ),
                      )
                    : items.isEmpty
                        ? const EmptyState(
                            icon: Icons.notifications_none_rounded,
                            title: "You're all caught up",
                            message: 'Reminders about dates, RSVPs, tasks and budget will show up here.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                            itemCount: items.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (ctx, i) {
                              final r = items[i];
                              return Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => openEvent(ctx, r.eventId),
                                  child: Ink(
                                    padding: const EdgeInsets.all(14),
                                    decoration: Decor.card(radius: 14),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(9),
                                          decoration: BoxDecoration(
                                            color: r.color.withValues(alpha: 0.18),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Icon(r.icon, color: r.color, size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(r.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                                              const SizedBox(height: 3),
                                              Text(r.message,
                                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

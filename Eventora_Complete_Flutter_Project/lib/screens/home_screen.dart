import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/event_model.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../utils/decor.dart';
import '../utils/formatters.dart';
import '../utils/navigation.dart';
import '../utils/reminders.dart';
import '../widgets/app_background.dart';
import '../widgets/avatar_image.dart';
import '../widgets/common_widgets.dart';
import '../widgets/event_image.dart';
import '../widgets/gradient_button.dart';
import 'about_screen.dart';
import 'create_event_screen.dart';
import 'help_screen.dart';
import 'my_events_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _needEvent(BuildContext context) {
    showMessage(context, 'Create an event first to use this section.');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final events = context.watch<EventProvider>();
    final event = events.upcoming;
    final reminders = buildReminders(events.events);

    void section(EventSection s) {
      if (event == null) {
        _needEvent(context);
      } else {
        openSection(context, event.id, s);
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: _HomeDrawer(),
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
            children: [
              Row(
                children: [
                  Builder(
                    builder: (ctx) => IconButton(
                      onPressed: () => Scaffold.of(ctx).openDrawer(),
                      icon: const Icon(Icons.menu_rounded, size: 28),
                    ),
                  ),
                  const Spacer(),
                  Stack(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const NotificationsScreen(showBack: true)),
                        ),
                        icon: const Icon(Icons.notifications_none_rounded, size: 28),
                      ),
                      if (auth.notificationsEnabled && reminders.isNotEmpty)
                        Positioned(
                          right: 10,
                          top: 10,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hello, ${auth.firstName} 👋',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        const Text("Let's plan something amazing!",
                            style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  AvatarImage(user: auth.user, size: 46),
                ],
              ),
              const SizedBox(height: 20),
              const SectionTitle('Upcoming Event'),
              if (event == null)
                _NoEventCard(onCreate: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const CreateEventScreen())))
              else ...[
                _UpcomingCard(event: event),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        icon: Icons.account_balance_wallet_rounded,
                        color: AppColors.success,
                        label: 'Total Budget',
                        value: Fmt.money(event.totalBudget),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(
                        icon: Icons.pie_chart_rounded,
                        color: AppColors.secondary,
                        label: 'Spent',
                        value: Fmt.money(event.spent),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(
                        icon: Icons.savings_rounded,
                        color: event.remaining < 0 ? AppColors.danger : AppColors.warning,
                        label: 'Remaining',
                        value: Fmt.money(event.remaining),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 22),
              SectionTitle('Quick Access', action: 'See All >', onAction: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MyEventsScreen(showBack: true)));
              }),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.05,
                children: [
                  _QuickTile(Icons.account_balance_wallet_rounded, 'Budget', AppColors.secondary, () => section(EventSection.budget)),
                  _QuickTile(Icons.storefront_rounded, 'Venue', AppColors.warning, () => section(EventSection.venue)),
                  _QuickTile(Icons.restaurant_menu_rounded, 'Menu', const Color(0xFFFF6FB5), () => section(EventSection.menu)),
                  _QuickTile(Icons.people_alt_rounded, 'Guests', AppColors.secondary, () => section(EventSection.guests)),
                  _QuickTile(Icons.checklist_rounded, 'Checklist', AppColors.info, () => section(EventSection.checklist)),
                  _QuickTile(Icons.settings_rounded, 'Settings', AppColors.accent, () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openEvent(context, event.id),
      child: Container(
        height: 150,
        decoration: Decor.card(radius: 18),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            EventImage(event: event),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xE6100B2B), Color(0x33100B2B)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(event.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_month_rounded, size: 15),
                        const SizedBox(width: 6),
                        Text(Fmt.date(event.date), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoEventCard extends StatelessWidget {
  const _NoEventCard({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: Decor.card(radius: 18),
      child: Column(
        children: [
          const Icon(Icons.celebration_rounded, size: 40, color: AppColors.secondary),
          const SizedBox(height: 10),
          const Text('No events yet', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Create your first event to start planning.',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          GradientButton(label: 'Create Event', icon: Icons.add_rounded, onPressed: onCreate, height: 46),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile(this.icon, this.label, this.color, this.onTap);

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          decoration: Decor.card(radius: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    void go(Widget page) {
      Navigator.of(context).pop();
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    }

    return Drawer(
      backgroundColor: AppColors.card,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  AvatarImage(user: auth.user, size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(auth.user?.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        Text(auth.user?.email ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white12),
            ListTile(
              leading: const Icon(Icons.event_note_rounded, color: AppColors.secondary),
              title: const Text('My Events'),
              onTap: () => go(const MyEventsScreen(showBack: true)),
            ),
            ListTile(
              leading: const Icon(Icons.add_circle_outline_rounded, color: AppColors.secondary),
              title: const Text('Create Event'),
              onTap: () => go(const CreateEventScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.settings_rounded, color: AppColors.secondary),
              title: const Text('Settings'),
              onTap: () => go(const SettingsScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.help_rounded, color: AppColors.secondary),
              title: const Text('Help & Support'),
              onTap: () => go(const HelpScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.info_rounded, color: AppColors.secondary),
              title: const Text('About Eventora'),
              onTap: () => go(const AboutScreen()),
            ),
          ],
        ),
      ),
    );
  }
}

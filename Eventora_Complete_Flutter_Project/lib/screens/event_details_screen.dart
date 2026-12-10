import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../providers/event_provider.dart';
import '../utils/formatters.dart';
import '../utils/navigation.dart';
import '../widgets/app_background.dart';
import '../widgets/common_widgets.dart';
import '../widgets/event_image.dart';
import 'create_event_screen.dart';

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.eventId});

  final String eventId;

  Future<void> _delete(BuildContext context) async {
    final ok = await confirmDelete(context,
        title: 'Delete event?', message: 'This removes the event with all its budget, guests, menu and tasks.');
    if (!ok || !context.mounted) return;
    final nav = Navigator.of(context);
    await context.read<EventProvider>().deleteEvent(eventId);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final e = context.watch<EventProvider>().byId(eventId);
    if (e == null) {
      return const Scaffold(body: AppBackground(child: Center(child: CircularProgressIndicator())));
    }

    final sections = <(IconData, Color, String, String, EventSection)>[
      (Icons.account_balance_wallet_rounded, AppColors.warning, 'Budget Management',
          '${Fmt.money(e.spent)} of ${Fmt.money(e.totalBudget)}', EventSection.budget),
      (Icons.storefront_rounded, AppColors.info, 'Venue Details', e.location, EventSection.venue),
      (Icons.restaurant_menu_rounded, const Color(0xFFFF6FB5), 'Menu Plan',
          '${e.menu.length} item${e.menu.length == 1 ? '' : 's'}', EventSection.menu),
      (Icons.people_alt_rounded, AppColors.secondary, 'Guest List',
          '${e.confirmedGuests} confirmed of ${e.guests.length}', EventSection.guests),
      (Icons.checklist_rounded, AppColors.warning, 'Checklist',
          '${e.doneTasks} of ${e.tasks.length} completed', EventSection.checklist),
    ];

    return Scaffold(
      body: AppBackground(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 260,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  EventImage(event: e),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x99100B2B), Colors.transparent, Color(0xF2100B2B)],
                        stops: [0, 0.4, 1],
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          const Expanded(
                            child: Text('My Event',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                          ),
                          PopupMenuButton<String>(
                            color: AppColors.cardLight,
                            icon: const Icon(Icons.more_vert_rounded),
                            onSelected: (v) {
                              if (v == 'edit') {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => CreateEventScreen(eventId: eventId)),
                                );
                              } else {
                                _delete(context);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit event')),
                              PopupMenuItem(value: 'delete', child: Text('Delete event')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 16,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              Text('${Fmt.date(e.date)} • ${e.expectedGuests} Guests',
                                  style: const TextStyle(color: AppColors.accent, fontSize: 13)),
                            ],
                          ),
                        ),
                        CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.85),
                          child: IconButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => CreateEventScreen(eventId: eventId)),
                            ),
                            icon: const Icon(Icons.edit_rounded, size: 18, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          icon: Icons.account_balance_wallet_rounded,
                          color: AppColors.warning,
                          label: 'Budget',
                          value: Fmt.compactMoney(e.totalBudget),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatTile(
                          icon: Icons.pie_chart_rounded,
                          color: AppColors.secondary,
                          label: 'Spent',
                          value: Fmt.compactMoney(e.spent),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatTile(
                          icon: Icons.donut_large_rounded,
                          color: e.remaining < 0 ? AppColors.danger : AppColors.info,
                          label: 'Remaining',
                          value: Fmt.compactMoney(e.remaining),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const SectionTitle('Event Sections'),
                  for (final s in sections)
                    MenuRow(
                      icon: s.$1,
                      iconColor: s.$2,
                      title: s.$3,
                      subtitle: s.$4,
                      onTap: () => openSection(context, eventId, s.$5),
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

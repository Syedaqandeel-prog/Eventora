import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../providers/event_provider.dart';
import '../utils/decor.dart';
import '../utils/formatters.dart';
import '../utils/navigation.dart';
import '../widgets/app_background.dart';
import '../widgets/common_widgets.dart';
import '../widgets/event_image.dart';
import '../widgets/gradient_button.dart';
import 'create_event_screen.dart';

class MyEventsScreen extends StatelessWidget {
  const MyEventsScreen({super.key, required this.showBack});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final events = context.watch<EventProvider>().sorted;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ScreenHeader(title: 'My Events', showBack: showBack),
              Expanded(
                child: events.isEmpty
                    ? EmptyState(
                        icon: Icons.event_busy_rounded,
                        title: 'No events yet',
                        message: 'Tap below to create your first event.',
                        action: GradientButton(
                          label: 'Create Event',
                          icon: Icons.add_rounded,
                          height: 46,
                          onPressed: () => Navigator.of(context)
                              .push(MaterialPageRoute(builder: (_) => const CreateEventScreen())),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                        itemCount: events.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (ctx, i) {
                          final e = events[i];
                          return Dismissible(
                            key: ValueKey(e.id),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) => confirmDelete(ctx,
                                title: 'Delete event?',
                                message: '"${e.name}" and all its budget, guests and tasks will be removed.'),
                            onDismissed: (_) => ctx.read<EventProvider>().deleteEvent(e.id),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              decoration: BoxDecoration(
                                color: AppColors.danger.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.delete_rounded, color: Colors.white),
                            ),
                            child: GestureDetector(
                              onTap: () => openEvent(ctx, e.id),
                              child: Container(
                                height: 96,
                                decoration: Decor.card(radius: 16),
                                clipBehavior: Clip.antiAlias,
                                child: Row(
                                  children: [
                                    SizedBox(width: 110, height: double.infinity, child: EventImage(event: e)),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(e.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                                            const SizedBox(height: 4),
                                            Text('${Fmt.date(e.date)} • ${e.type}',
                                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                            const SizedBox(height: 6),
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(4),
                                              child: LinearProgressIndicator(
                                                value: e.taskProgress,
                                                minHeight: 5,
                                                backgroundColor: Colors.white12,
                                                valueColor: const AlwaysStoppedAnimation(AppColors.secondary),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.only(right: 8),
                                      child: Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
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

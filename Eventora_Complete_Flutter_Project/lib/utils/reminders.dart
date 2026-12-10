import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/event_model.dart';
import '../models/guest.dart';

class Reminder {
  const Reminder({
    required this.eventId,
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
  });

  final String eventId;
  final IconData icon;
  final Color color;
  final String title;
  final String message;
}

/// Builds in-app reminders from the current event data (no push service needed).
List<Reminder> buildReminders(List<EventModel> events, {bool includeDateReminders = true}) {
  final out = <Reminder>[];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  for (final e in events) {
    final days = DateTime(e.date.year, e.date.month, e.date.day).difference(today).inDays;

    if (includeDateReminders && days >= 0 && days <= 30) {
      out.add(Reminder(
        eventId: e.id,
        icon: Icons.event_rounded,
        color: AppColors.secondary,
        title: days == 0 ? '${e.name} is today!' : '${e.name} in $days day${days == 1 ? '' : 's'}',
        message: 'Make sure everything is ready for your ${e.type.toLowerCase()}.',
      ));
    }

    final pending = e.guests.where((g) => g.rsvp == Rsvp.pending).length;
    if (pending > 0) {
      out.add(Reminder(
        eventId: e.id,
        icon: Icons.people_alt_rounded,
        color: AppColors.warning,
        title: '$pending guest${pending == 1 ? '' : 's'} yet to reply',
        message: '${e.name}: follow up on pending RSVPs.',
      ));
    }

    final open = e.tasks.length - e.doneTasks;
    if (e.tasks.isNotEmpty && open > 0) {
      out.add(Reminder(
        eventId: e.id,
        icon: Icons.checklist_rounded,
        color: AppColors.info,
        title: '$open task${open == 1 ? '' : 's'} left',
        message: '${e.name}: ${e.doneTasks} of ${e.tasks.length} tasks completed.',
      ));
    }

    if (e.totalBudget > 0 && e.spent > e.totalBudget) {
      out.add(Reminder(
        eventId: e.id,
        icon: Icons.warning_amber_rounded,
        color: AppColors.danger,
        title: 'Over budget',
        message: '${e.name}: spending has exceeded the total budget.',
      ));
    } else if (e.totalBudget > 0 && e.spent / e.totalBudget >= 0.9) {
      out.add(Reminder(
        eventId: e.id,
        icon: Icons.account_balance_wallet_rounded,
        color: AppColors.warning,
        title: 'Budget almost used',
        message: '${e.name}: over 90% of the budget is spent.',
      ));
    }
  }
  return out;
}

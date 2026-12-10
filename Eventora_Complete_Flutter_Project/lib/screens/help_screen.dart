import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../utils/decor.dart';
import '../widgets/app_background.dart';
import '../widgets/common_widgets.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = <(String, String)>[
    ('How do I create an event?',
        'Tap the "+" button in the bottom bar, fill in the event details and tap Create Event.'),
    ('How is my budget calculated?',
        'Spent is the sum of all expenses you add in Budget Management. Remaining = Total Budget − Spent, and updates instantly.'),
    ('How do I update a guest\'s RSVP?',
        'Open Guest List and tap the status label (Confirmed / Pending / Declined) next to a guest, or use Edit.'),
    ('How do I edit or delete an item?',
        'Use the ⋮ menu on expenses and guests, the pencil icon on tasks and menu items, or swipe a task or event left to delete it.'),
    ('Where is my data stored?',
        'Everything is stored locally on this device, so it is available offline and survives closing the app. Uninstalling the app removes it.'),
    ('How is the checklist progress calculated?',
        'Progress = completed tasks ÷ total tasks. It updates as soon as you tick a task or add or remove one.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Help & Support'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    const SectionTitle('Frequently Asked Questions'),
                    for (final f in _faqs)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: Decor.card(radius: 14),
                        child: Theme(
                          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            iconColor: AppColors.secondary,
                            collapsedIconColor: AppColors.textSecondary,
                            title: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
                            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                            expandedCrossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(f.$2, style: const TextStyle(color: AppColors.textSecondary, height: 1.4)),
                            ],
                          ),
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

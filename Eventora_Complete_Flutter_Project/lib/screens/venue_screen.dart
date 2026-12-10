import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/expense.dart';
import '../providers/event_provider.dart';
import '../utils/decor.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/app_background.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common_widgets.dart';
import '../widgets/gradient_button.dart';

class VenueScreen extends StatelessWidget {
  const VenueScreen({super.key, required this.eventId});

  final String eventId;

  Future<void> _edit(BuildContext context) async {
    final e = context.read<EventProvider>().byId(eventId);
    if (e == null) return;
    final location = TextEditingController(text: e.location);
    final contact = TextEditingController(text: e.venueContact);
    final notes = TextEditingController(text: e.venueNotes);
    final key = GlobalKey<FormState>();

    await showFormSheet<void>(
      context,
      title: 'Edit Venue Details',
      child: Form(
        key: key,
        child: Column(
          children: [
            AppTextField(
              controller: location,
              label: 'Venue / Location',
              hint: 'e.g. Royal Banquet Hall',
              icon: Icons.location_on_rounded,
              validator: (v) => Validators.required(v, 'Location'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: contact,
              label: 'Venue Contact',
              hint: 'Phone number or contact person',
              icon: Icons.phone_rounded,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: notes,
              label: 'Notes',
              hint: 'Parking, timing, decoration rules...',
              icon: Icons.notes_rounded,
              maxLines: 3,
            ),
            const SizedBox(height: 18),
            Builder(
              builder: (ctx) => GradientButton(
                label: 'Save',
                onPressed: () async {
                  if (!key.currentState!.validate()) return;
                  final nav = Navigator.of(ctx);
                  await ctx.read<EventProvider>().updateEvent(
                        eventId,
                        location: location.text,
                        venueContact: contact.text,
                        venueNotes: notes.text,
                      );
                  nav.pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final e = context.watch<EventProvider>().byId(eventId);
    if (e == null) return const Scaffold(body: AppBackground(child: SizedBox.shrink()));

    Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.secondary, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(value.isEmpty ? 'Not added yet' : value,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: value.isEmpty ? AppColors.textSecondary : Colors.white)),
                  ],
                ),
              ),
            ],
          ),
        );

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Venue Details'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: Decor.card(radius: 18),
                      child: Column(
                        children: [
                          row(Icons.location_on_rounded, 'Venue / Location', e.location),
                          const Divider(color: Colors.white12, height: 1),
                          row(Icons.calendar_month_rounded, 'Event Date', Fmt.longDate(e.date)),
                          const Divider(color: Colors.white12, height: 1),
                          row(Icons.groups_rounded, 'Expected Guests', '${e.expectedGuests}'),
                          const Divider(color: Colors.white12, height: 1),
                          row(Icons.phone_rounded, 'Venue Contact', e.venueContact),
                          const Divider(color: Colors.white12, height: 1),
                          row(Icons.notes_rounded, 'Notes', e.venueNotes),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: Decor.card(radius: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.account_balance_wallet_rounded, color: AppColors.warning),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text('Venue expenses so far', style: TextStyle(color: AppColors.textSecondary)),
                          ),
                          Text(Fmt.money(e.spentFor(ExpenseCategory.venue)),
                              style: const TextStyle(fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: GradientButton(label: 'Edit Venue Details', icon: Icons.edit_rounded, onPressed: () => _edit(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

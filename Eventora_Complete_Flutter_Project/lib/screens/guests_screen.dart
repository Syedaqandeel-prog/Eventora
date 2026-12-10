import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/event_model.dart';
import '../models/guest.dart';
import '../providers/event_provider.dart';
import '../utils/decor.dart';
import '../utils/validators.dart';
import '../widgets/app_background.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common_widgets.dart';
import '../widgets/gradient_button.dart';

class GuestsScreen extends StatefulWidget {
  const GuestsScreen({super.key, required this.eventId});

  final String eventId;

  @override
  State<GuestsScreen> createState() => _GuestsScreenState();
}

class _GuestsScreenState extends State<GuestsScreen> {
  final _search = TextEditingController();
  String _query = '';
  Rsvp? _filter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _guestForm(EventModel e, {Guest? existing}) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final phone = TextEditingController(text: existing?.phone ?? '');
    final key = GlobalKey<FormState>();
    var rsvp = existing?.rsvp ?? Rsvp.pending;

    await showFormSheet<void>(
      context,
      title: existing == null ? 'Add Guest' : 'Edit Guest',
      child: StatefulBuilder(
        builder: (ctx, setSt) => Form(
          key: key,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                controller: name,
                label: 'Guest Name',
                hint: 'e.g. Ayesha Khan',
                icon: Icons.person_rounded,
                validator: Validators.name,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: phone,
                label: 'Phone Number',
                hint: 'e.g. +92 300 1234567',
                icon: Icons.phone_rounded,
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              const SizedBox(height: 14),
              const Text('RSVP Status',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final r in Rsvp.values)
                    ChoiceChip(
                      label: Text(r.label),
                      selected: rsvp == r,
                      onSelected: (_) => setSt(() => rsvp = r),
                      selectedColor: r.color.withValues(alpha: 0.35),
                      backgroundColor: AppColors.cardLight,
                      side: BorderSide(color: rsvp == r ? r.color : AppColors.border),
                      labelStyle: const TextStyle(color: Colors.white),
                      showCheckmark: false,
                    ),
                ],
              ),
              const SizedBox(height: 18),
              GradientButton(
                label: existing == null ? 'Add Guest' : 'Save Changes',
                onPressed: () async {
                  if (!key.currentState!.validate()) return;
                  final nav = Navigator.of(ctx);
                  final p = ctx.read<EventProvider>();
                  if (existing == null) {
                    await p.addGuest(e.id, name.text, phone.text, rsvp);
                  } else {
                    await p.updateGuest(e.id, existing.id, name: name.text, phone: phone.text, rsvp: rsvp);
                  }
                  nav.pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _changeRsvp(EventModel e, Guest g) async {
    final picked = await showModalBottomSheet<Rsvp>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            Text('RSVP for ${g.name}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 6),
            for (final r in Rsvp.values)
              ListTile(
                leading: Icon(Icons.circle, color: r.color, size: 14),
                title: Text(r.label),
                trailing: g.rsvp == r ? const Icon(Icons.check_rounded, color: AppColors.secondary) : null,
                onTap: () => Navigator.pop(ctx, r),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      await context.read<EventProvider>().setRsvp(e.id, g.id, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = context.watch<EventProvider>().byId(widget.eventId);
    if (e == null) return const Scaffold(body: AppBackground(child: SizedBox.shrink()));

    final q = _query.trim().toLowerCase();
    final list = e.guests.where((g) {
      if (_filter != null && g.rsvp != _filter) return false;
      if (q.isEmpty) return true;
      return g.name.toLowerCase().contains(q) || g.phone.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Guest Management'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _CountCard(
                        icon: Icons.person_rounded,
                        color: AppColors.info,
                        label: 'Total Guests',
                        value: e.guests.length.toString(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CountCard(
                        icon: Icons.check_circle_rounded,
                        color: AppColors.success,
                        label: 'Confirmed',
                        value: e.confirmedGuests.toString(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppTextField(
                  controller: _search,
                  hint: 'Search guests...',
                  icon: Icons.search_rounded,
                  onChanged: (v) => setState(() => _query = v),
                  suffix: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () => setState(() {
                            _search.clear();
                            _query = '';
                          }),
                          icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                        ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  children: [
                    _FilterChip(label: 'All', selected: _filter == null, color: AppColors.secondary, onTap: () => setState(() => _filter = null)),
                    for (final r in Rsvp.values)
                      _FilterChip(label: r.label, selected: _filter == r, color: r.color, onTap: () => setState(() => _filter = r)),
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyState(
                        icon: Icons.group_off_rounded,
                        title: e.guests.isEmpty ? 'No guests yet' : 'No matches',
                        message: e.guests.isEmpty
                            ? 'Add your first guest to start tracking RSVPs.'
                            : 'Try a different search or filter.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (ctx, i) {
                          final g = list[i];
                          return Container(
                            padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                            decoration: Decor.card(radius: 14),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: AppColors.primary,
                                  child: Text(g.initials,
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(g.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 2),
                                      Text(g.phone,
                                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _changeRsvp(e, g),
                                  child: StatusChip(label: g.rsvp.label, color: g.rsvp.color),
                                ),
                                PopupMenuButton<String>(
                                  color: AppColors.cardLight,
                                  icon: const Icon(Icons.more_vert_rounded, color: AppColors.textSecondary, size: 20),
                                  onSelected: (v) async {
                                    if (v == 'edit') {
                                      await _guestForm(e, existing: g);
                                    } else {
                                      final ok = await confirmDelete(context,
                                          title: 'Delete guest?', message: '${g.name} will be removed from the list.');
                                      if (ok && context.mounted) {
                                        await context.read<EventProvider>().deleteGuest(e.id, g.id);
                                      }
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: GradientButton(
                  label: 'Add Guest',
                  icon: Icons.add_rounded,
                  onPressed: () => _guestForm(e),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({required this.icon, required this.color, required this.label, required this.value});

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: Decor.card(radius: 16),
      child: Row(
        children: [
          CircleAvatar(radius: 20, backgroundColor: color.withValues(alpha: 0.2), child: Icon(icon, color: color)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.color, required this.onTap});

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: color.withValues(alpha: 0.35),
        backgroundColor: AppColors.cardLight,
        side: BorderSide(color: selected ? color : AppColors.border),
        labelStyle: const TextStyle(color: Colors.white, fontSize: 12.5),
        showCheckmark: false,
      ),
    );
  }
}

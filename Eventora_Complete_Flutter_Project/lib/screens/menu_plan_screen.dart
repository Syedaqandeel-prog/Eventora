import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/event_model.dart';
import '../models/menu_item.dart';
import '../providers/event_provider.dart';
import '../utils/decor.dart';
import '../utils/validators.dart';
import '../widgets/app_background.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common_widgets.dart';
import '../widgets/gradient_button.dart';

class MenuPlanScreen extends StatelessWidget {
  const MenuPlanScreen({super.key, required this.eventId});

  final String eventId;

  Future<void> _form(BuildContext context, EventModel e, {MenuItem? existing}) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final key = GlobalKey<FormState>();
    var course = existing?.course ?? MenuCourse.main;

    await showFormSheet<void>(
      context,
      title: existing == null ? 'Add Menu Item' : 'Edit Menu Item',
      child: StatefulBuilder(
        builder: (ctx, setSt) => Form(
          key: key,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                controller: name,
                label: 'Dish / Item',
                hint: 'e.g. Chicken Biryani',
                icon: Icons.restaurant_rounded,
                validator: (v) => Validators.required(v, 'Item name'),
              ),
              const SizedBox(height: 14),
              const Text('Course',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in MenuCourse.values)
                    ChoiceChip(
                      label: Text(c.label),
                      selected: course == c,
                      onSelected: (_) => setSt(() => course = c),
                      selectedColor: AppColors.primary.withValues(alpha: 0.5),
                      backgroundColor: AppColors.cardLight,
                      side: BorderSide(color: course == c ? AppColors.secondary : AppColors.border),
                      labelStyle: const TextStyle(color: Colors.white),
                      showCheckmark: false,
                    ),
                ],
              ),
              const SizedBox(height: 18),
              GradientButton(
                label: existing == null ? 'Add Item' : 'Save Changes',
                onPressed: () async {
                  if (!key.currentState!.validate()) return;
                  final nav = Navigator.of(ctx);
                  final p = ctx.read<EventProvider>();
                  if (existing == null) {
                    await p.addMenuItem(e.id, name.text, course);
                  } else {
                    await p.updateMenuItem(e.id, existing.id, name: name.text, course: course);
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

  @override
  Widget build(BuildContext context) {
    final e = context.watch<EventProvider>().byId(eventId);
    if (e == null) return const Scaffold(body: AppBackground(child: SizedBox.shrink()));

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Menu Plan'),
              Expanded(
                child: e.menu.isEmpty
                    ? const EmptyState(
                        icon: Icons.restaurant_menu_rounded,
                        title: 'No menu items',
                        message: 'Plan starters, mains, desserts and drinks for your guests.',
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                        children: [
                          for (final course in MenuCourse.values)
                            if (e.menu.any((m) => m.course == course)) ...[
                              SectionTitle(course.label),
                              for (final m in e.menu.where((m) => m.course == course))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Container(
                                    padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                                    decoration: Decor.card(radius: 14),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                        ),
                                        IconButton(
                                          onPressed: () => _form(context, e, existing: m),
                                          icon: const Icon(Icons.edit_rounded, size: 18, color: AppColors.textSecondary),
                                        ),
                                        IconButton(
                                          onPressed: () async {
                                            final ok = await confirmDelete(context,
                                                title: 'Delete item?', message: '"${m.name}" will be removed.');
                                            if (ok && context.mounted) {
                                              await context.read<EventProvider>().deleteMenuItem(e.id, m.id);
                                            }
                                          },
                                          icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.danger),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                        ],
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: GradientButton(label: 'Add Menu Item', icon: Icons.add_rounded, onPressed: () => _form(context, e)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

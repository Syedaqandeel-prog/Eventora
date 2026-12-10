import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/checklist_task.dart';
import '../models/event_model.dart';
import '../providers/event_provider.dart';
import '../utils/decor.dart';
import '../utils/validators.dart';
import '../widgets/app_background.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common_widgets.dart';
import '../widgets/gradient_button.dart';

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key, required this.eventId});

  final String eventId;

  Future<void> _taskForm(BuildContext context, EventModel e, {ChecklistTask? existing}) async {
    final title = TextEditingController(text: existing?.title ?? '');
    final key = GlobalKey<FormState>();
    await showFormSheet<void>(
      context,
      title: existing == null ? 'Add Task' : 'Edit Task',
      child: Form(
        key: key,
        child: Column(
          children: [
            AppTextField(
              controller: title,
              hint: 'e.g. Book the caterer',
              icon: Icons.task_alt_rounded,
              validator: (v) => Validators.required(v, 'Task name'),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 18),
            Builder(
              builder: (ctx) => GradientButton(
                label: existing == null ? 'Add Task' : 'Save Changes',
                onPressed: () async {
                  if (!key.currentState!.validate()) return;
                  final nav = Navigator.of(ctx);
                  final p = ctx.read<EventProvider>();
                  if (existing == null) {
                    await p.addTask(e.id, title.text);
                  } else {
                    await p.renameTask(e.id, existing.id, title.text);
                  }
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

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Event Checklist'),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${e.doneTasks} of ${e.tasks.length} Completed',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: e.taskProgress),
                        duration: const Duration(milliseconds: 400),
                        builder: (_, v, __) => LinearProgressIndicator(
                          value: v,
                          minHeight: 8,
                          backgroundColor: Colors.white12,
                          valueColor: const AlwaysStoppedAnimation(AppColors.secondary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: e.tasks.isEmpty
                    ? const EmptyState(
                        icon: Icons.checklist_rounded,
                        title: 'No tasks',
                        message: 'Add your first task to start tracking progress.',
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                        children: [
                          for (final t in e.tasks)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Dismissible(
                                key: ValueKey(t.id),
                                direction: DismissDirection.endToStart,
                                confirmDismiss: (_) =>
                                    confirmDelete(context, title: 'Delete task?', message: '"${t.title}" will be removed.'),
                                onDismissed: (_) => context.read<EventProvider>().deleteTask(e.id, t.id),
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  decoration: BoxDecoration(
                                    color: AppColors.danger.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(Icons.delete_rounded),
                                ),
                                child: Container(
                                  decoration: Decor.card(radius: 14),
                                  child: Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(left: 6),
                                        child: Checkbox(
                                          value: t.done,
                                          shape: const CircleBorder(),
                                          activeColor: AppColors.primary,
                                          side: const BorderSide(color: AppColors.textSecondary, width: 1.6),
                                          onChanged: (_) => context.read<EventProvider>().toggleTask(e.id, t.id),
                                        ),
                                      ),
                                      Expanded(
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () => context.read<EventProvider>().toggleTask(e.id, t.id),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 14),
                                            child: Text(
                                              t.title,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: t.done ? AppColors.textSecondary : Colors.white,
                                                decoration: t.done ? TextDecoration.lineThrough : null,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () => _taskForm(context, e, existing: t),
                                        icon: const Icon(Icons.edit_rounded, size: 18, color: AppColors.textSecondary),
                                        tooltip: 'Edit',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.lightbulb_rounded, color: AppColors.warning),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text.rich(TextSpan(children: [
                                    TextSpan(text: 'Tip: ', style: TextStyle(fontWeight: FontWeight.w800)),
                                    TextSpan(
                                      text: 'Send invitations at least 2 weeks before the event! Swipe a task left to delete it.',
                                      style: TextStyle(color: AppColors.textSecondary),
                                    ),
                                  ])),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: GradientButton(
                  label: 'Add Task',
                  icon: Icons.add_rounded,
                  onPressed: () => _taskForm(context, e),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/event_model.dart';
import '../models/expense.dart';
import '../providers/event_provider.dart';
import '../utils/decor.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/app_background.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common_widgets.dart';
import '../widgets/gradient_button.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key, required this.eventId});

  final String eventId;

  Future<void> _editBudget(BuildContext context, EventModel e) async {
    final c = TextEditingController(text: e.totalBudget.round().toString());
    final key = GlobalKey<FormState>();
    await showFormSheet<void>(
      context,
      title: 'Total Budget',
      child: Form(
        key: key,
        child: Column(
          children: [
            AppTextField(
              controller: c,
              hint: 'e.g. 500000',
              icon: Icons.account_balance_wallet_rounded,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) => Validators.amount(v, 'Budget'),
            ),
            const SizedBox(height: 18),
            Builder(
              builder: (ctx) => GradientButton(
                label: 'Save',
                onPressed: () async {
                  if (!key.currentState!.validate()) return;
                  final nav = Navigator.of(ctx);
                  await ctx.read<EventProvider>().updateEvent(e.id, budget: double.parse(c.text.trim()));
                  nav.pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _expenseForm(BuildContext context, EventModel e, {Expense? existing}) async {
    final title = TextEditingController(text: existing?.title ?? '');
    final amount = TextEditingController(text: existing == null ? '' : existing.amount.round().toString());
    final key = GlobalKey<FormState>();
    var category = existing?.category ?? ExpenseCategory.venue;

    await showFormSheet<void>(
      context,
      title: existing == null ? 'Add Expense' : 'Edit Expense',
      child: StatefulBuilder(
        builder: (ctx, setSt) => Form(
          key: key,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                controller: title,
                label: 'Description',
                hint: 'e.g. Hall booking advance',
                icon: Icons.receipt_long_rounded,
                validator: (v) => Validators.required(v, 'Description'),
              ),
              const SizedBox(height: 14),
              const Text('Category',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in ExpenseCategory.values)
                    ChoiceChip(
                      label: Text(c.label),
                      selected: category == c,
                      onSelected: (_) => setSt(() => category = c),
                      selectedColor: c.color.withValues(alpha: 0.35),
                      backgroundColor: AppColors.cardLight,
                      side: BorderSide(color: category == c ? c.color : AppColors.border),
                      labelStyle: const TextStyle(color: Colors.white),
                      avatar: Icon(c.icon, size: 16, color: c.color),
                      showCheckmark: false,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: amount,
                label: 'Amount (Rs.)',
                hint: 'e.g. 25000',
                icon: Icons.payments_rounded,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: Validators.amount,
              ),
              const SizedBox(height: 18),
              GradientButton(
                label: existing == null ? 'Add Expense' : 'Save Changes',
                onPressed: () async {
                  if (!key.currentState!.validate()) return;
                  final nav = Navigator.of(ctx);
                  final p = ctx.read<EventProvider>();
                  final value = double.parse(amount.text.trim());
                  if (existing == null) {
                    await p.addExpense(e.id, title.text, category, value);
                  } else {
                    await p.updateExpense(e.id, existing.id,
                        title: title.text, category: category, amount: value);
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

    final over = e.spent > e.totalBudget;
    final percent = e.totalBudget <= 0 ? 0 : (e.spent / e.totalBudget * 100).round();

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Budget Management'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: AppColors.buttonGradient,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 6)),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Budget', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(Fmt.money(e.totalBudget),
                                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _editBudget(context, e),
                            icon: const Icon(Icons.edit_rounded),
                            tooltip: 'Edit total budget',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        SizedBox(
                          width: 130,
                          height: 130,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 130,
                                height: 130,
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: e.spentRatio),
                                  duration: const Duration(milliseconds: 700),
                                  curve: Curves.easeOutCubic,
                                  builder: (_, v, __) => CircularProgressIndicator(
                                    value: v,
                                    strokeWidth: 12,
                                    strokeCap: StrokeCap.round,
                                    backgroundColor: Colors.white12,
                                    valueColor: AlwaysStoppedAnimation(over ? AppColors.danger : AppColors.success),
                                  ),
                                ),
                              ),
                              Text('$percent%', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 22),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Spent', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(Fmt.money(e.spent),
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                              ),
                              const SizedBox(height: 14),
                              Text(over ? 'Over budget by' : 'Remaining',
                                  style: TextStyle(color: over ? AppColors.danger : AppColors.textSecondary, fontSize: 12)),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(Fmt.money(e.remaining.abs()),
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: over ? AppColors.danger : Colors.white)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const SectionTitle('Expenses Breakdown'),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: Decor.card(radius: 16),
                      child: Column(
                        children: [
                          for (final c in ExpenseCategory.values)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  Container(width: 10, height: 10, decoration: BoxDecoration(color: c.color, shape: BoxShape.circle)),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(c.label)),
                                  Text(Fmt.money(e.spentFor(c)), style: const TextStyle(fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SectionTitle('All Expenses (${e.expenses.length})'),
                    if (e.expenses.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: Decor.card(radius: 16),
                        child: const Center(
                          child: Text('No expenses yet. Tap "Add Expense" to record one.',
                              textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
                        ),
                      )
                    else
                      for (final x in e.expenses.reversed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                            decoration: Decor.card(radius: 14),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: x.category.color.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(x.category.icon, color: x.category.color, size: 18),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(x.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontWeight: FontWeight.w600)),
                                      Text(x.category.label,
                                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                Text(Fmt.money(x.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
                                PopupMenuButton<String>(
                                  color: AppColors.cardLight,
                                  icon: const Icon(Icons.more_vert_rounded, color: AppColors.textSecondary, size: 20),
                                  onSelected: (v) async {
                                    if (v == 'edit') {
                                      await _expenseForm(context, e, existing: x);
                                    } else {
                                      final ok = await confirmDelete(context,
                                          title: 'Delete expense?', message: '"${x.title}" will be removed.');
                                      if (ok && context.mounted) {
                                        await context.read<EventProvider>().deleteExpense(e.id, x.id);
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
                          ),
                        ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: GradientButton(
                  label: 'Add Expense',
                  icon: Icons.add_rounded,
                  onPressed: () => _expenseForm(context, e),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

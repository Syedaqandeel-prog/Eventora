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

Future<void> _expenseForm(
  BuildContext context,
  EventModel e, {
  Expense? existing,
  String? initialTitle,
  ExpenseCategory? initialCategory,
}) async {
  final title =
      TextEditingController(text: existing?.title ?? initialTitle ?? '');
  final amount = TextEditingController(
      text: existing == null ? '' : existing.amount.round().toString());
  final key = GlobalKey<FormState>();
  var category = existing?.category ?? initialCategory ?? ExpenseCategory.venue;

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
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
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
                    side: BorderSide(
                        color: category == c ? c.color : AppColors.border),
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

class _ExpenseGroup {
  _ExpenseGroup(this.title);

  final String title;
  final List<Expense> expenses = [];

  double get total => expenses.fold(0, (sum, expense) => sum + expense.amount);
  ExpenseCategory get category => expenses.first.category;
}

List<_ExpenseGroup> _groupExpenses(Iterable<Expense> expenses) {
  final groups = <String, _ExpenseGroup>{};
  for (final expense in expenses) {
    final title = expense.title.trim().isEmpty
        ? 'Untitled Expense'
        : expense.title.trim();
    final key = title.toLowerCase();
    (groups[key] ??= _ExpenseGroup(title)).expenses.add(expense);
  }
  return groups.values.toList();
}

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
                  await ctx
                      .read<EventProvider>()
                      .updateEvent(e.id, budget: double.parse(c.text.trim()));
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
    if (e == null) {
      return const Scaffold(body: AppBackground(child: SizedBox.shrink()));
    }

    final over = e.spent > e.totalBudget;
    final percent =
        e.totalBudget <= 0 ? 0 : (e.spent / e.totalBudget * 100).round();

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
                          BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 6)),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Budget',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 12.5)),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(Fmt.money(e.totalBudget),
                                      style: const TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w800)),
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
                                  builder: (_, v, __) =>
                                      CircularProgressIndicator(
                                    value: v,
                                    strokeWidth: 12,
                                    strokeCap: StrokeCap.round,
                                    backgroundColor: Colors.white12,
                                    valueColor: AlwaysStoppedAnimation(over
                                        ? AppColors.danger
                                        : AppColors.success),
                                  ),
                                ),
                              ),
                              Text('$percent%',
                                  style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 22),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Spent',
                                  style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12)),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(Fmt.money(e.spent),
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800)),
                              ),
                              const SizedBox(height: 14),
                              Text(over ? 'Over budget by' : 'Remaining',
                                  style: TextStyle(
                                      color: over
                                          ? AppColors.danger
                                          : AppColors.textSecondary,
                                      fontSize: 12)),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(Fmt.money(e.remaining.abs()),
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: over
                                            ? AppColors.danger
                                            : Colors.white)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const SectionTitle('Expenses Breakdown'),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: Decor.card(radius: 16),
                      child: Column(
                        children: [
                          for (final c in ExpenseCategory.values)
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => Navigator.of(context)
                                    .push(MaterialPageRoute<void>(
                                  builder: (_) => BudgetDetailsScreen(
                                    eventId: e.id,
                                    title: c.label,
                                    category: c,
                                  ),
                                )),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(
                                    children: [
                                      Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                              color: c.color,
                                              shape: BoxShape.circle)),
                                      const SizedBox(width: 10),
                                      Expanded(child: Text(c.label)),
                                      Text(Fmt.money(e.spentFor(c)),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.chevron_right_rounded,
                                          size: 18,
                                          color: AppColors.textSecondary),
                                    ],
                                  ),
                                ),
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
                          child: Text(
                              'No expenses yet. Tap "Add Expense" to record one.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textSecondary)),
                        ),
                      )
                    else
                      for (final group in _groupExpenses(e.expenses.reversed))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => Navigator.of(context)
                                  .push(MaterialPageRoute<void>(
                                builder: (_) => BudgetDetailsScreen(
                                  eventId: e.id,
                                  title: group.title,
                                  expenseTitle: group.title,
                                ),
                              )),
                              child: Ink(
                                padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                                decoration: Decor.card(radius: 14),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: group.category.color
                                            .withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(group.category.icon,
                                          color: group.category.color,
                                          size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(group.title,
                                              softWrap: true,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w600)),
                                          Text(
                                            '${group.expenses.length} ${group.expenses.length == 1 ? 'expense' : 'expenses'}',
                                            style: const TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(Fmt.money(group.total),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                    PopupMenuButton<String>(
                                      color: AppColors.cardLight,
                                      icon: const Icon(Icons.more_vert_rounded,
                                          color: AppColors.textSecondary,
                                          size: 20),
                                      onSelected: (v) async {
                                        if (v == 'add') {
                                          await _expenseForm(
                                            context,
                                            e,
                                            initialTitle: group.title,
                                            initialCategory: group.category,
                                          );
                                        } else {
                                          final ok = await confirmDelete(
                                            context,
                                            title: 'Delete expenses?',
                                            message:
                                                'All expenses under "${group.title}" will be removed.',
                                          );
                                          if (ok && context.mounted) {
                                            final provider =
                                                context.read<EventProvider>();
                                            for (final expense
                                                in group.expenses) {
                                              await provider.deleteExpense(
                                                  e.id, expense.id);
                                            }
                                          }
                                        }
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                            value: 'add', child: Text('Add')),
                                        PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Delete')),
                                      ],
                                    ),
                                    const Icon(Icons.chevron_right_rounded,
                                        size: 18,
                                        color: AppColors.textSecondary),
                                  ],
                                ),
                              ),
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

class BudgetDetailsScreen extends StatelessWidget {
  const BudgetDetailsScreen({
    super.key,
    required this.eventId,
    required this.title,
    this.category,
    this.expenseTitle,
  });

  final String eventId;
  final String title;
  final ExpenseCategory? category;
  final String? expenseTitle;

  List<Expense> _expensesFor(EventModel event) {
    if (category != null) {
      return event.expenses
          .where((expense) => expense.category == category)
          .toList()
          .reversed
          .toList();
    }
    final key = expenseTitle?.trim().toLowerCase();
    return event.expenses
        .where((expense) => expense.title.trim().toLowerCase() == key)
        .toList()
        .reversed
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final event = context.watch<EventProvider>().byId(eventId);
    if (event == null) {
      return const Scaffold(body: AppBackground(child: SizedBox.shrink()));
    }
    final expenses = _expensesFor(event);
    final total =
        expenses.fold<double>(0, (sum, expense) => sum + expense.amount);

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: '$title Details'),
              Expanded(
                child: expenses.isEmpty
                    ? const EmptyState(
                        icon: Icons.receipt_long_rounded,
                        title: 'No expenses found',
                        message:
                            'Add an expense to start tracking this category.',
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: Decor.card(radius: 16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('Total expenses',
                                          style: TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12)),
                                      const SizedBox(height: 4),
                                      Text(Fmt.money(total),
                                          style: const TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.w800)),
                                    ],
                                  ),
                                ),
                                Text(
                                    '${expenses.length} ${expenses.length == 1 ? 'item' : 'items'}',
                                    style: const TextStyle(
                                        color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          const SectionTitle('Expense Details'),
                          for (final expense in expenses)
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
                                        color: expense.category.color
                                            .withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(expense.category.icon,
                                          color: expense.category.color,
                                          size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(expense.title,
                                              softWrap: true,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w600)),
                                          Text(expense.category.label,
                                              style: const TextStyle(
                                                  color:
                                                      AppColors.textSecondary,
                                                  fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(Fmt.money(expense.amount),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                    PopupMenuButton<String>(
                                      color: AppColors.cardLight,
                                      icon: const Icon(Icons.more_vert_rounded,
                                          color: AppColors.textSecondary,
                                          size: 20),
                                      onSelected: (value) async {
                                        if (value == 'edit') {
                                          await _expenseForm(context, event,
                                              existing: expense);
                                        } else {
                                          final ok = await confirmDelete(
                                            context,
                                            title: 'Delete expense?',
                                            message:
                                                '"${expense.title}" will be removed.',
                                          );
                                          if (ok && context.mounted) {
                                            await context
                                                .read<EventProvider>()
                                                .deleteExpense(
                                                    event.id, expense.id);
                                          }
                                        }
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                            value: 'edit', child: Text('Edit')),
                                        PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Delete')),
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
                  onPressed: () => _expenseForm(
                    context,
                    event,
                    initialTitle: expenseTitle,
                    initialCategory: category,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

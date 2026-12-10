import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

enum ExpenseCategory { venue, food, decoration, photography, others }

extension ExpenseCategoryX on ExpenseCategory {
  String get label => switch (this) {
        ExpenseCategory.venue => 'Venue',
        ExpenseCategory.food => 'Food',
        ExpenseCategory.decoration => 'Decoration',
        ExpenseCategory.photography => 'Photography',
        ExpenseCategory.others => 'Others',
      };

  Color get color => switch (this) {
        ExpenseCategory.venue => const Color(0xFFC17AFF),
        ExpenseCategory.food => const Color(0xFFFF8A3D),
        ExpenseCategory.decoration => const Color(0xFFFFD23F),
        ExpenseCategory.photography => const Color(0xFF3DDC97),
        ExpenseCategory.others => AppColors.info,
      };

  IconData get icon => switch (this) {
        ExpenseCategory.venue => Icons.location_city_rounded,
        ExpenseCategory.food => Icons.restaurant_rounded,
        ExpenseCategory.decoration => Icons.auto_awesome_rounded,
        ExpenseCategory.photography => Icons.photo_camera_rounded,
        ExpenseCategory.others => Icons.more_horiz_rounded,
      };
}

class Expense {
  Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
  });

  final String id;
  String title;
  ExpenseCategory category;
  double amount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category.name,
        'amount': amount,
      };

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        category: ExpenseCategory.values.firstWhere(
          (c) => c.name == j['category'],
          orElse: () => ExpenseCategory.others,
        ),
        amount: (j['amount'] as num?)?.toDouble() ?? 0,
      );
}

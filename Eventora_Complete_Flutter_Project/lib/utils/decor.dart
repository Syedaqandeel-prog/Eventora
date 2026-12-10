import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class Decor {
  Decor._();

  static BoxDecoration card({double radius = 16, Color? color}) => BoxDecoration(
        color: color ?? AppColors.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      );
}

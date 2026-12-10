import 'dart:io';

import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../models/user_profile.dart';

class AvatarImage extends StatelessWidget {
  const AvatarImage({super.key, required this.user, this.size = 96});

  final UserProfile? user;
  final double size;

  @override
  Widget build(BuildContext context) {
    final path = user?.avatarPath;
    final ImageProvider provider = (path != null && File(path).existsSync())
        ? FileImage(File(path))
        : const AssetImage(AppAssets.avatar);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.secondary, width: 2.5),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.5), blurRadius: 18),
        ],
        image: DecorationImage(image: provider, fit: BoxFit.cover),
      ),
    );
  }
}

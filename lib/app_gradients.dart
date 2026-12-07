import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract final class AppGradients {
  static const LinearGradient headerBlue = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.primaryDark,
      AppColors.primary,
      AppColors.oxygenBlue,
    ],
  );

  static const LinearGradient statusGreen = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      AppColors.normalGreenLight,
      Color(0xFFE9FBF1),
    ],
  );
}
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

abstract final class AppNavigationBarTheme {
  static final NavigationBarThemeData data = NavigationBarThemeData(
    backgroundColor: AppColors.brandNavy,
    indicatorColor: AppColors.accentBlue,
    surfaceTintColor: Colors.transparent,
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => AppTextStyles.badgeLabel.copyWith(
        color: _colorFor(states),
      ),
    ),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(color: _colorFor(states)),
    ),
  );

  static Color _colorFor(Set<WidgetState> states) =>
      states.contains(WidgetState.selected)
          ? AppColors.textOnDark
          : AppColors.infoSurface;
}

import 'package:flutter/painting.dart';
import 'package:team3/shared/design/app_colors.dart';

/// Ҳамаи услубҳои матн. `TextStyle(...)`-и нав дар саҳифаҳо насозед — `copyWith` кунед.
class AppTextStyles {
  AppTextStyles._();

  /// Дар Android 'cursive' — ҳарфи дастнавис (Dancing Script). Дар ҷои дигар — шрифти оддӣ.
  static const TextStyle logo = TextStyle(
    fontFamily: 'cursive',
    fontSize: 30,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.2,
  );
  static const TextStyle title = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const TextStyle username = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const TextStyle body = TextStyle(
    fontSize: 14,
    color: AppColors.textPrimary,
  );
  static const TextStyle secondary = TextStyle(
    fontSize: 14,
    color: AppColors.textSecondary,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: AppColors.textSecondary,
  );
  static const TextStyle count = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.onDark,
  );
  static const TextStyle link = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );
  static const TextStyle onDark = TextStyle(
    fontSize: 14,
    color: AppColors.onDark,
  );
}

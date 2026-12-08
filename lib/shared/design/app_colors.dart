import 'package:flutter/painting.dart';

/// ЯГОНА палитраи лоиҳа — dark, мисли Instagram-и ҳозира. Дар `lib/pages/` `Colors.*` ва `Color(0x...)` манъ аст
/// (test/architecture_test.dart месанҷад). Ранги нав лозим шуд — ба Team lead гӯед.
class AppColors {
  AppColors._();

  // Асос
  static const Color background = Color(0xFF0C1014);
  static const Color surface = Color(0xFF1C2127);
  static const Color inputFill = Color(0xFF25292E);
  static const Color divider = Color(0xFF2B3036);

  // Матн
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFFA8A8A8);
  static const Color link = Color(0xFFE0F1FF);

  // Тугмаҳо ва амалҳо
  static const Color primary = Color(0xFF4A5DF9);

  /// Матни кабуд: «Requests», «Follow» ва ғ.
  static const Color accent = Color(0xFF708DFF);
  static const Color primaryDisabled = Color(0xFF2E3A8C);
  static const Color like = Color(0xFFFF3040);
  static const Color error = Color(0xFFED4956);
  static const Color success = Color(0xFF58C322);

  // Chat
  static const Color bubbleMine = Color(0xFF4A5DF9);
  static const Color bubbleOther = Color(0xFF25292E);

  // Stories ва Reels (дар заминаи сиёҳ)
  static const Color dark = Color(0xFF000000);
  static const Color onDark = Color(0xFFFFFFFF);
  static const Color overlay = Color(0x66000000);
  static const Color overlayStrong = Color(0xB3000000);
  static const Color storySeen = Color(0xFF3A3F45);

  /// Расми холии корбар (доира бо одамча).
  static const Color avatarFill = Color(0xFFE6E6E6);
  static const Color avatarIcon = Color(0xFF8E949B);
  static const List<Color> storyGradient = [
    Color(0xFFFEDA75),
    Color(0xFFFA7E1E),
    Color(0xFFD62976),
    Color(0xFF962FBF),
    Color(0xFF4F5BD5),
  ];

  static const Color transparent = Color(0x00000000);
}

import 'package:flutter/painting.dart';

/// ЯГОНА палитраи лоиҳа. Дар `lib/pages/` `Colors.*` ва `Color(0x...)` манъ аст
/// (test/architecture_test.dart месанҷад). Ранги нав лозим шуд — ба Team lead гӯед.
class AppColors {
  AppColors._();

  // Асос
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFAFAFA);
  static const Color inputFill = Color(0xFFEFEFEF);
  static const Color divider = Color(0xFFDBDBDB);

  // Матн
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF737373);
  static const Color link = Color(0xFF00376B);

  // Тугмаҳо ва амалҳо
  static const Color primary = Color(0xFF0095F6);
  static const Color primaryDisabled = Color(0xFFB2DFFC);
  static const Color like = Color(0xFFFF3040);
  static const Color error = Color(0xFFED4956);
  static const Color success = Color(0xFF58C322);

  // Chat
  static const Color bubbleMine = Color(0xFF3797F0);
  static const Color bubbleOther = Color(0xFFEFEFEF);

  // Stories ва Reels (дар заминаи сиёҳ)
  static const Color dark = Color(0xFF000000);
  static const Color onDark = Color(0xFFFFFFFF);
  static const Color overlay = Color(0x66000000);
  static const Color overlayStrong = Color(0xB3000000);
  static const Color storySeen = Color(0xFFDBDBDB);
  static const List<Color> storyGradient = [
    Color(0xFFFEDA75),
    Color(0xFFFA7E1E),
    Color(0xFFD62976),
    Color(0xFF962FBF),
    Color(0xFF4F5BD5),
  ];

  static const Color transparent = Color(0x00000000);
}

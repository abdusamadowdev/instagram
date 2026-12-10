import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';

/// Экрани матнӣ: «Помощь», «Статус профиля», «Информация».
class InfoView extends StatelessWidget {
  const InfoView({
    super.key,
    required this.title,
    required this.icon,
    required this.heading,
    required this.text,
  });

  final String title;
  final IconData icon;
  final String heading;
  final String text;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      padding: const EdgeInsets.all(AppSizes.xl),
      children: [
        const SizedBox(height: AppSizes.xl),
        Icon(icon, size: 72, color: AppColors.textPrimary),
        const SizedBox(height: AppSizes.l),
        Text(
          heading,
          textAlign: TextAlign.center,
          style: AppTextStyles.title.copyWith(fontSize: 22),
        ),
        const SizedBox(height: AppSizes.m),
        Text(text, textAlign: TextAlign.center, style: AppTextStyles.secondary),
      ],
    ),
  );
}

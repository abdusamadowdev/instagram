import 'package:flutter/material.dart';
import 'package:team3/pages/settings/models/settings_post_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/pages/settings/widgets/settings_media_thumb.dart';

/// Катак дар grid: расм/видео, иконаи видео, санаи story, доираи интихоб.
class ContentCell extends StatelessWidget {
  const ContentCell({
    super.key,
    required this.item,
    required this.onTap,
    this.showDate = false,
    this.selecting = false,
    this.selected = false,
  });

  final SettingsPostModel item;
  final VoidCallback onTap;
  final bool showDate;
  final bool selecting;
  final bool selected;

  static const _months = [
    'янв.',
    'февр.',
    'мар.',
    'апр.',
    'мая',
    'июн.',
    'июл.',
    'авг.',
    'сент.',
    'окт.',
    'нояб.',
    'дек.',
  ];

  @override
  Widget build(BuildContext context) {
    final date = item.createdAt?.toLocal();
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: AppColors.inputFill,
            child: SettingsMediaThumb(file: item.file),
          ),
          if (item.isVideo && !selecting)
            const Positioned(
              top: AppSizes.s,
              right: AppSizes.s,
              child: Icon(
                Icons.play_circle_outline,
                size: 20,
                color: AppColors.onDark,
                shadows: [Shadow(color: AppColors.overlay, blurRadius: 4)],
              ),
            ),
          if (showDate && date != null)
            Positioned(
              top: AppSizes.s,
              left: AppSizes.s,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.s,
                  vertical: AppSizes.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSizes.radius),
                ),
                child: Column(
                  children: [
                    Text('${date.day}', style: AppTextStyles.count),
                    Text(
                      _months[date.month - 1],
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (selecting) ...[
            if (selected) const ColoredBox(color: AppColors.overlay),
            Positioned(
              top: AppSizes.s,
              right: AppSizes.s,
              child: Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected ? AppColors.primary : AppColors.onDark,
                size: 24,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

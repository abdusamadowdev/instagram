import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Як доира дар сатри stories: avatar бо ҳалқа + ном.
/// [showAdd] — нишони кабуди «+» (барои «Your story»).
class StoryCircle extends StatelessWidget {
  const StoryCircle({
    super.key,
    required this.image,
    required this.label,
    required this.onTap,
    this.hasStory = true,
    this.seen = false,
    this.showAdd = false,
    this.onAdd,
    this.isLoading = false,
    this.labelIsSecondary = false,
  });

  final String image;
  final String label;
  final VoidCallback onTap;
  final bool hasStory;
  final bool seen;
  final bool showAdd;
  final VoidCallback? onAdd;
  final bool isLoading;
  final bool labelIsSecondary;

  /// Андозаи пурра бо ҳалқа — мисли Instagram (~ 80px).
  static const double _avatar = 62;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      child: Column(
        children: [
          GestureDetector(
            onTap: onTap,
            child: SizedBox.square(
              dimension: _avatar + 10,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  AvatarView(
                    image: image,
                    size: hasStory ? _avatar : _avatar + 6,
                    hasStory: hasStory,
                    storySeen: seen,
                  ),
                  if (isLoading)
                    const SizedBox.square(
                      dimension: _avatar + 10,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  if (showAdd)
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: GestureDetector(
                        onTap: onAdd,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.background,
                              width: 2.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            size: 16,
                            color: AppColors.onDark,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: AppTextStyles.small.copyWith(
              color: labelIsSecondary
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

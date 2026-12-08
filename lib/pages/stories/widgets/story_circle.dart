import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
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
  });

  final String image;
  final String label;
  final VoidCallback onTap;
  final bool hasStory;
  final bool seen;
  final bool showAdd;
  final VoidCallback? onAdd;
  final bool isLoading;

  static const double _size = AppSizes.avatarStory;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size + AppSizes.m,
      child: Column(
        children: [
          GestureDetector(
            onTap: onTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AvatarView(
                  image: image,
                  size: _size,
                  hasStory: hasStory,
                  storySeen: seen,
                ),
                if (isLoading)
                  const Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.all(2),
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  ),
                if (showAdd)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: onAdd,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.background,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 14,
                          color: AppColors.onDark,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

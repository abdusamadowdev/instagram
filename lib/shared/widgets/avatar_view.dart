import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';

/// Расми корбар. `hasStory: true` — ҳалқаи рангаи story.
class AvatarView extends StatelessWidget {
  const AvatarView({
    super.key,
    required this.image,
    this.size = AppSizes.avatarMedium,
    this.hasStory = false,
    this.storySeen = false,
  });

  /// Номи файл аз сервер ё суроғаи пурра.
  final String? image;
  final double size;
  final bool hasStory;
  final bool storySeen;

  @override
  Widget build(BuildContext context) {
    final url = ApiConfig.imageUrl(image);
    final circle = CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.inputFill,
      foregroundImage: url.isEmpty ? null : NetworkImage(url),
      child: Icon(
        Icons.person,
        size: size * 0.6,
        color: AppColors.textSecondary,
      ),
    );
    if (!hasStory) return circle;

    return Container(
      padding: const EdgeInsets.all(AppSizes.storyRing),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: storySeen ? AppColors.storySeen : null,
        gradient: storySeen
            ? null
            : const LinearGradient(
                colors: AppColors.storyGradient,
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.storyRing),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.background,
        ),
        child: circle,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';

/// Расми пост / story / reel аз сервер, бо ҷойи холӣ ҳангоми боркунӣ ё хато.
class NetworkImageView extends StatelessWidget {
  const NetworkImageView({
    super.key,
    required this.image,
    this.fit = BoxFit.cover,
  });

  final String? image;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final url = ApiConfig.imageUrl(image);
    const placeholder = ColoredBox(
      color: AppColors.inputFill,
      child: Center(
        child: Icon(Icons.image_outlined, color: AppColors.textSecondary),
      ),
    );
    if (url.isEmpty) return placeholder;
    return Image.network(
      url,
      fit: fit,
      errorBuilder: (_, _, _) => placeholder,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
    );
  }
}

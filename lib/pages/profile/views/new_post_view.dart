import 'package:flutter/material.dart';
import 'package:team3/pages/profile/models/picked_media_model.dart';
import 'package:team3/pages/profile/views/gallery_view.dart';

/// Даромад ба сохтани пост (route `AppRoutes.newPost` ва «➕» дар менюи поён).
/// Галереяи сиёҳро мекушояд → тамошо → «Новая публикация / Новое видео Reels».
/// Бармегардонад `true`, агар нашр шуд.
class NewPostView extends StatelessWidget {
  const NewPostView({super.key, this.mode = CreateMode.post});

  final CreateMode mode;

  @override
  Widget build(BuildContext context) => GalleryView(mode: mode);
}

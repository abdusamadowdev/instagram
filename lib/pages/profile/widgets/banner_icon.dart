import 'package:flutter/material.dart';
import 'package:team3/pages/profile/models/banner_model.dart';

/// Нишонаи ҳар баннер.
IconData bannerIcon(BannerKind kind) => switch (kind) {
  BannerKind.facebook => Icons.facebook,
  BannerKind.whatsapp => Icons.chat_outlined,
  BannerKind.prompt => Icons.person_outline,
  BannerKind.mentions => Icons.chat_bubble_outline,
  BannerKind.hours => Icons.access_time,
  BannerKind.places => Icons.location_on_outlined,
};

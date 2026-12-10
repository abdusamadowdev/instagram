import 'package:flutter/material.dart';
import 'package:team3/pages/settings/models/settings_user_model.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Сатри корбар бо элементи дилхоҳ дар тарафи рост (checkbox, тугма).
class SettingsUserTile extends StatelessWidget {
  const SettingsUserTile({
    super.key,
    required this.user,
    required this.trailing,
    this.onTap,
  });

  final SettingsUserModel user;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.l,
        vertical: AppSizes.s,
      ),
      child: Row(
        children: [
          AvatarView(image: user.image, size: 54),
          const SizedBox(width: AppSizes.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.username.copyWith(fontSize: 14),
                ),
                if (user.fullName.isNotEmpty)
                  Text(
                    user.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.secondary,
                  ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    ),
  );
}

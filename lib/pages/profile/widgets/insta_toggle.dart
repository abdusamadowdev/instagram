import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';

/// Switch-и сиёҳу сафед, мисли Instagram.
class InstaToggle extends StatelessWidget {
  const InstaToggle({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Switch(
    value: value,
    onChanged: onChanged,
    activeThumbColor: AppColors.onDark,
    activeTrackColor: AppColors.textPrimary,
    inactiveThumbColor: AppColors.onDark,
    inactiveTrackColor: AppColors.divider,
    trackOutlineColor: const WidgetStatePropertyAll(AppColors.transparent),
  );
}

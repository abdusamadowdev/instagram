// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ИВАЗ КАРДАНИ АККАУНТ (варақи поён, мисли Instagram).
// Рӯйхати аккаунтҳое, ки дар ин дастгоҳ ворид шудаанд (TokenStorage.accounts),
// пахш → ба он аккаунт гузаштан → Home; «Илова кардани аккаунт» → Login.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/token/token_storage.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Варақи аккаунтҳо (мисли Instagram): аккаунтҳои воридшуда — пахш → гузариш;
/// «Илова кардани аккаунт» → саҳифаи login.
// ▶ ВАРАҚРО МЕКУШОЯД: аккаунтҳо + «Илова кардани аккаунт».
Future<void> showAccountsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (sheet) {
      final accounts = TokenStorage.accounts;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSizes.m),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSizes.s),
            for (final a in accounts)
              ListTile(
                leading: const AvatarView(image: '', size: 44),
                title: Text(
                  a.userName.isEmpty ? a.userId : a.userName,
                  style: AppTextStyles.username,
                ),
                trailing: a.token == TokenStorage.token
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : const Icon(
                        Icons.radio_button_unchecked,
                        color: AppColors.textSecondary,
                      ),
                onTap: () async {
                  if (a.token == TokenStorage.token) {
                    Navigator.pop(sheet);
                    return;
                  }
                  await TokenStorage.switchTo(a.token);
                  if (!context.mounted) return;
                  // Ҳама саҳифаҳо бо аккаунти нав аз нав сохта мешаванд.
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil(AppRoutes.shell, (_) => false);
                },
              ),
            ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.divider),
                ),
                child: const Icon(Icons.add),
              ),
              title: const Text(
                'Илова кардани аккаунт',
                style: AppTextStyles.body,
              ),
              onTap: () {
                Navigator.pop(sheet);
                Navigator.of(context).pushNamed(AppRoutes.login);
              },
            ),
            const SizedBox(height: AppSizes.s),
          ],
        ),
      );
    },
  );
}

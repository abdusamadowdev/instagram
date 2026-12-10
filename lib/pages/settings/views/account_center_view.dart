import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/settings/view_models/account_view_model.dart';
import 'package:team3/pages/settings/views/change_password_view.dart';
import 'package:team3/pages/settings/widgets/settings_tile.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// «Центр аккаунтов»: профиль, личные данные, пароль, удаление аккаунта.
class AccountCenterView extends StatelessWidget {
  const AccountCenterView({super.key});

  Future<void> _delete(BuildContext context, AccountViewModel vm) async {
    final ok = await confirmAction(
      context,
      title: 'Удалить аккаунт?',
      message: 'Ваш профиль, фото, видео, комментарии и подписчики будут удалены навсегда.',
      action: 'Удалить',
    );
    if (!ok || !context.mounted) return;
    if (await vm.deleteAccount() && context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
    } else if (context.mounted) {
      showSettingsToast(context, vm.error ?? 'Ошибка');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<AccountViewModel>(
      create: AccountViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final a = vm.account;
        return Scaffold(
          appBar: AppBar(title: const Text('Центр аккаунтов')),
          body: ListView(
            children: [
              if (a != null)
                Padding(
                  padding: const EdgeInsets.all(AppSizes.l),
                  child: Container(
                    padding: const EdgeInsets.all(AppSizes.l),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: [
                        AvatarView(image: a.image, size: 56),
                        const SizedBox(width: AppSizes.m),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.fullName.isEmpty ? a.userName : a.fullName,
                                style: AppTextStyles.username.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'Instagram · ${a.userName}',
                                style: AppTextStyles.secondary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (vm.isLoading)
                const Padding(
                  padding: EdgeInsets.all(AppSizes.xl),
                  child: Center(child: CircularProgressIndicator()),
                ),
              const SettingsHeader('Настройки аккаунта'),
              SettingsTile(
                icon: Icons.badge_outlined,
                title: 'Личные данные',
                onTap: a == null ? null : () => _showPersonal(context, vm),
              ),
              SettingsTile(
                icon: Icons.shield_outlined,
                title: 'Пароль и безопасность',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChangePasswordView()),
                ),
              ),
              const SettingsGap(),
              SettingsTile(
                icon: Icons.delete_outline,
                title: 'Удалить аккаунт',
                color: AppColors.error,
                chevron: false,
                onTap: vm.isLoading ? null : () => _delete(context, vm),
              ),
              if (vm.error != null) SettingsFooter(vm.error!),
            ],
          ),
        );
      },
    );
  }

  void _showPersonal(BuildContext context, AccountViewModel vm) {
    final a = vm.account!;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Личные данные')),
          body: ListView(
            children: [
              const SettingsFooter(
                'Эти данные используются для вашего аккаунта. Они не будут видны в вашем профиле.',
              ),
              SettingsTile(title: 'Имя', subtitle: _or(a.fullName)),
              SettingsTile(
                title: 'Имя пользователя',
                subtitle: _or(a.userName),
              ),
              if (a.email.isNotEmpty)
                SettingsTile(title: 'Электронный адрес', subtitle: a.email),
              SettingsTile(title: 'Пол', subtitle: _or(a.gender)),
            ],
          ),
        ),
      ),
    );
  }

  static String _or(String v) => v.isEmpty ? 'Не указано' : v;
}

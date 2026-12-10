import 'package:flutter/material.dart';
import 'package:team3/pages/settings/models/settings_option_model.dart';
import 'package:team3/pages/settings/view_models/toggle_settings_view_model.dart';
import 'package:team3/pages/settings/widgets/settings_tile.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/loading_view.dart';

/// Экрани интихоби як вариант («Действия в ленте друзей» ва ғ.).
class ChoiceSettingsView extends StatelessWidget {
  const ChoiceSettingsView({super.key, required this.config});

  final ChoiceConfig config;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ToggleSettingsViewModel>(
      create: ToggleSettingsViewModel.new,
      onReady: (vm) => vm.loadChoice(config),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(title: Text(config.title)),
        body: !vm.ready
            ? const LoadingView()
            : ListView(
                children: [
                  if (config.header != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.l,
                        AppSizes.l,
                        AppSizes.l,
                        AppSizes.s,
                      ),
                      child: Text(
                        config.header!,
                        style: AppTextStyles.secondary.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  for (final o in config.options)
                    SettingsTile(
                      title: o.title,
                      onTap: () => vm.choose(config, o.value),
                      trailing: RadioMark(selected: vm.choice == o.value),
                    ),
                  if (config.footer != null) SettingsFooter(config.footer!),
                ],
              ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:team3/pages/settings/models/settings_option_model.dart';
import 'package:team3/pages/settings/view_models/toggle_settings_view_model.dart';
import 'package:team3/pages/settings/widgets/settings_tile.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/loading_view.dart';

/// Экрани тугмаҳои on/off аз рӯи [ToggleConfig] («Уведомления» ва ғ.).
class ToggleSettingsView extends StatelessWidget {
  const ToggleSettingsView({super.key, required this.config});

  final ToggleConfig config;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ToggleSettingsViewModel>(
      create: ToggleSettingsViewModel.new,
      onReady: (vm) => vm.loadToggles(config),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(title: Text(config.title)),
        body: !vm.ready
            ? const LoadingView()
            : ListView(
                children: [
                  for (var i = 0; i < config.sections.length; i++) ...[
                    if (i > 0 && config.sections[i].title != null)
                      const SettingsGap(),
                    if (config.sections[i].title != null)
                      SettingsHeader(config.sections[i].title!),
                    for (final o in config.sections[i].options)
                      SettingsTile(
                        title: o.title,
                        subtitle: o.subtitle,
                        icon: o.icon,
                        onTap: () => vm.toggle(o, !vm.valueOf(o)),
                        trailing: InstaSwitch(
                          value: vm.valueOf(o),
                          onChanged: (v) => vm.toggle(o, v),
                        ),
                      ),
                    if (config.sections[i].footer != null)
                      SettingsFooter(config.sections[i].footer!),
                  ],
                ],
              ),
      ),
    );
  }
}

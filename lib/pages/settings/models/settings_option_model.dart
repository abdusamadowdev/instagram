import 'package:flutter/widgets.dart';

/// Як тугмаи on/off дар экранҳои танзимот (дар телефон нигоҳ дошта мешавад).
class ToggleOption {
  const ToggleOption({
    required this.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.defaultValue = false,
  });

  final String key;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool defaultValue;
}

/// Гурӯҳи тугмаҳо бо сарлавҳа ва матни поён.
class ToggleSection {
  const ToggleSection({this.title, required this.options, this.footer});

  final String? title;
  final List<ToggleOption> options;
  final String? footer;
}

/// Як вариант дар экрани интихоб (radio).
class ChoiceOption {
  const ChoiceOption(this.value, this.title);

  final String value;
  final String title;
}

/// Тавсифи экрани интихоб: «Действия в ленте друзей», «Язык» ва ғ.
class ChoiceConfig {
  const ChoiceConfig({
    required this.key,
    required this.title,
    required this.options,
    required this.defaultValue,
    this.header,
    this.footer,
  });

  final String key;
  final String title;
  final List<ChoiceOption> options;
  final String defaultValue;
  final String? header;
  final String? footer;

  String titleOf(String value) => options
      .firstWhere((o) => o.value == value, orElse: () => options.first)
      .title;
}

/// Тавсифи экрани тугмаҳо: «Уведомления», «Конфиденциальность» ва ғ.
class ToggleConfig {
  const ToggleConfig({required this.title, required this.sections});

  final String title;
  final List<ToggleSection> sections;
}

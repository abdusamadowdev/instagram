import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Заметкаи ман — як ҷо барои Чат ва Профил.
///
/// Заметкаро Чат (Sino) месозад ва нигоҳ медорад: калиди
/// `chat_<userId>_note` (JSON: text, createdAt, …), 24 соат зинда.
/// Профил онро аз ҳамин ҷо мехонад ва ҳубобчаи болои аватарро нишон медиҳад.
/// Чат пас аз ҳар сабт [current]-ро нав мекунад, то Профил фавран бинад.
class MyNoteStorage {
  MyNoteStorage._();

  static const lifetime = Duration(hours: 24);

  /// Матни заметкаи ҳозира; null — заметка нест ё 24 соат гузашт.
  static final ValueNotifier<String?> current = ValueNotifier(null);

  /// Муҳаррири заметкаи Чат. Чат онро ҳангоми оғоз сабт мекунад, то Профил
  /// ҳамон саҳифаро кушояд (саҳифаҳо ҳамдигарро import карда наметавонанд).
  static Future<void> Function(BuildContext context)? openEditor;

  static String get _key => 'chat_${TokenStorage.userId}_note';

  /// Аз дастгоҳ мехонад ва [current]-ро нав мекунад.
  static Future<String?> refresh() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    current.value = parse(raw);
    return current.value;
  }

  /// JSON-и заметкаи Чат → матн (бо санҷиши 24 соат).
  static String? parse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final created = DateTime.tryParse('${j['createdAt'] ?? ''}');
      if (created != null && DateTime.now().isAfter(created.add(lifetime))) {
        return null;
      }
      final parts = [
        '${j['sticker'] ?? ''}'.trim(),
        '${j['text'] ?? ''}'.trim(),
      ].where((s) => s.isNotEmpty && s != 'null');
      final text = parts.join(' ');
      if (text.isNotEmpty) return text;
      final music = '${j['music'] ?? ''}'.trim();
      return music.isEmpty || music == 'null' ? null : '♫ $music';
    } catch (_) {
      // Формати кӯҳна: танҳо матн.
      return raw.trim();
    }
  }
}

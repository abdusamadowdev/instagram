// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МАЪЛУМОТИ ЧАТ, КИ ДАР ДАСТГОҲ НИГОҲ ДОШТА МЕШАВАД.
// API барои инҳо нест, бинобар ин дар shared_preferences (ҷудо барои ҳар аккаунт):
//  lastSeen  — то кадом паём ман дидам (барои шумораи нахондаҳо);
//  pinned    — чатҳои боло часпонидашуда 📌;
//  muted     — чатҳои хомӯш 🔕;
//  blocked   — блокшудаҳо;
//  nicknames — лақабҳо (номи дигар барои ҳамсуҳбат).
// Тарафи дигар инҳоро намебинад.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/shared/token/token_storage.dart';

class ChatLocalStore {
  ChatLocalStore._();

  static final ChatLocalStore instance = ChatLocalStore._();

  // Барои кадом аккаунт бор шудааст (пас аз иваз — аз нав).
  String? _user;

  Map<int, int> lastSeen = {};
  Set<int> pinned = {};
  Set<int> muted = {};
  Set<int> blocked = {};
  Map<int, String> nicknames = {};

  String _key(String name) => 'chat_${TokenStorage.userId}_$name';

  // ▶ БОР КАРДАН (барои аккаунти ҳозира; агар аккаунт иваз шуда бошад — аз нав).
  Future<void> ensureLoaded() async {
    final me = TokenStorage.userId;
    if (_user == me) return;
    final p = await SharedPreferences.getInstance();
    lastSeen = _intMap(p.getString(_key('lastSeen')));
    pinned = _intSet(p.getStringList(_key('pinned')));
    muted = _intSet(p.getStringList(_key('muted')));
    blocked = _intSet(p.getStringList(_key('blocked')));
    nicknames = _strMap(p.getString(_key('nicknames')));
    _user = me;
  }

  // ▶ «Ман то паёми [messageId] дидам».
  Future<void> markSeen(int chatId, int messageId) async {
    if (messageId <= (lastSeen[chatId] ?? 0)) return;
    lastSeen[chatId] = messageId;
    final p = await SharedPreferences.getInstance();
    await p.setString(
      _key('lastSeen'),
      jsonEncode({for (final e in lastSeen.entries) '${e.key}': e.value}),
    );
  }

  // ▶ Pin / Mute / Block — гузоштан ё гирифтан.
  Future<void> toggle(String name, Set<int> set, int chatId) async {
    set.contains(chatId) ? set.remove(chatId) : set.add(chatId);
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_key(name), [for (final i in set) '$i']);
  }

  Future<void> togglePin(int chatId) => toggle('pinned', pinned, chatId);
  Future<void> toggleMute(int chatId) => toggle('muted', muted, chatId);
  Future<void> toggleBlock(int chatId) => toggle('blocked', blocked, chatId);

  // ▶ ЛАҚАБ: холӣ → нест кардан.
  Future<void> setNickname(int chatId, String name) async {
    final n = name.trim();
    n.isEmpty ? nicknames.remove(chatId) : nicknames[chatId] = n;
    final p = await SharedPreferences.getInstance();
    await p.setString(
      _key('nicknames'),
      jsonEncode({for (final e in nicknames.entries) '${e.key}': e.value}),
    );
  }

  // ---------- ёрдамчиҳо ----------
  static Map<int, int> _intMap(String? raw) {
    if (raw == null) return {};
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in m.entries)
          if (int.tryParse(e.key) != null)
            int.parse(e.key): (e.value as num).toInt(),
      };
    } on Object {
      return {};
    }
  }

  static Map<int, String> _strMap(String? raw) {
    if (raw == null) return {};
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in m.entries)
          if (int.tryParse(e.key) != null) int.parse(e.key): '${e.value}',
      };
    } on Object {
      return {};
    }
  }

  static Set<int> _intSet(List<String>? raw) => {
    for (final s in raw ?? const <String>[]) ?int.tryParse(s),
  };
}

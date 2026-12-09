import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/pages/profile/models/highlight_model.dart';
import 'package:team3/pages/profile/models/picked_media_model.dart';
import 'package:team3/pages/profile/models/profile_extras_model.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Чизҳое, ки сервер endpoint надорад ва дар телефон нигоҳ дошта мешаванд:
/// медиаи охирин, черновикҳо, маълумоти иловагӣ, Актуальное, объявления.
class ProfileStorage {
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  String _k(String key) => 'profile.${TokenStorage.userId}.$key';

  // ---------- Медиаи охирин («Недавние») ----------

  Future<List<PickedMediaModel>> recentMedia() async {
    final raw = (await _prefs).getStringList(_k('recent')) ?? const [];
    return [
      for (final s in raw)
        if (jsonDecode(s) case final Map<String, dynamic> m)
          PickedMediaModel.fromJson(m),
    ].where((m) => m.exists).toList();
  }

  Future<void> addRecent(List<PickedMediaModel> media) async {
    final current = await recentMedia();
    final merged = [
      ...media,
      ...current.where((m) => !media.contains(m)),
    ].take(60);
    await (await _prefs).setStringList(_k('recent'), [
      for (final m in merged) jsonEncode(m.toJson()),
    ]);
  }

  // ---------- Черновики ----------

  Future<List<PostDraftModel>> drafts() async {
    final raw = (await _prefs).getStringList(_k('drafts')) ?? const [];
    return [
      for (final s in raw)
        if (jsonDecode(s) case final Map<String, dynamic> m)
          PostDraftModel.fromJson(m),
    ].where((d) => d.media.any((m) => m.exists)).toList();
  }

  Future<void> _saveDrafts(List<PostDraftModel> list) async =>
      (await _prefs).setStringList(_k('drafts'), [
        for (final d in list) jsonEncode(d.toJson()),
      ]);

  Future<void> addDraft(PostDraftModel draft) async =>
      _saveDrafts([draft, ...await drafts()]);

  Future<void> removeDraft(PostDraftModel draft) async => _saveDrafts([
    for (final d in await drafts())
      if (d.createdAt != draft.createdAt) d,
  ]);

  // ---------- Маълумоти иловагии профил ----------

  Future<ProfileExtrasModel> extras() async {
    final raw = (await _prefs).getString(_k('extras'));
    if (raw == null) return const ProfileExtrasModel();
    final map = jsonDecode(raw);
    return map is Map<String, dynamic>
        ? ProfileExtrasModel.fromJson(map)
        : const ProfileExtrasModel();
  }

  Future<void> saveExtras(ProfileExtrasModel value) async =>
      (await _prefs).setString(_k('extras'), jsonEncode(value.toJson()));

  // ---------- Актуальное ----------

  Future<List<HighlightModel>> highlights() async => [
    for (final s in (await _prefs).getStringList(_k('highlights')) ?? const [])
      if (jsonDecode(s) case final Map<String, dynamic> m)
        HighlightModel.fromJson(m),
  ];

  Future<void> saveHighlights(List<HighlightModel> list) async =>
      (await _prefs).setStringList(_k('highlights'), [
        for (final h in list) jsonEncode(h.toJson()),
      ]);

  // ---------- Объявления ----------

  Future<List<PromotionModel>> promotions() async => [
    for (final s in (await _prefs).getStringList(_k('promotions')) ?? const [])
      if (jsonDecode(s) case final Map<String, dynamic> m)
        PromotionModel.fromJson(m),
  ];

  Future<void> addPromotion(PromotionModel p) async =>
      (await _prefs).setStringList(_k('promotions'), [
        jsonEncode(p.toJson()),
        for (final old in await promotions()) jsonEncode(old.toJson()),
      ]);
}

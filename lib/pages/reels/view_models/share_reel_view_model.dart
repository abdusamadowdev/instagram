import 'dart:async';

import 'package:team3/pages/reels/models/share_target_model.dart';
import 'package:team3/pages/reels/services/reels_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// Варақаи «Поделиться»: одамонро интихоб мекунем ва reel ба чаташон меравад.
class ShareReelViewModel extends BaseViewModel {
  ShareReelViewModel({ReelsService? service})
    : _service = service ?? ReelsService();

  final ReelsService _service;

  List<ShareTargetModel> _recent = [];
  List<ShareTargetModel> _found = [];
  String query = '';
  bool isSearching = false;
  bool isSending = false;
  Timer? _debounce;

  /// Интихобшудаҳо (тартибро нигоҳ медорем).
  final Map<String, ShareTargetModel> selected = {};

  List<ShareTargetModel> get people => query.isEmpty ? _recent : _found;

  bool get canSend => selected.isNotEmpty && !isSending;

  bool isSelected(ShareTargetModel t) => selected.containsKey(t.userId);

  /// Аввал касоне, ки бо онҳо чат дорем.
  Future<void> load() => run(() async {
    final seen = <String>{};
    _recent = (await _service.getChatPartners())
        .where((t) => seen.add(t.userId))
        .toList();
  });

  void search(String value) {
    query = value.trim();
    _debounce?.cancel();
    if (query.isEmpty) {
      _found = [];
      isSearching = false;
      update();
      return;
    }
    isSearching = true;
    update();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final q = query;
      try {
        final result = await _service.searchUsers(q);
        if (q == query) _found = result;
      } catch (_) {
        if (q == query) _found = [];
      }
      if (q == query) {
        isSearching = false;
        update();
      }
    });
  }

  void toggle(ShareTargetModel t) {
    if (selected.remove(t.userId) == null) selected[t.userId] = t;
    update();
  }

  /// Ба ҳар интихобшуда паём бо линки reel мефиристад.
  /// `true` — агар ҳама гирифтанд.
  Future<bool> send({required String link, String? note}) async {
    if (!canSend) return false;
    isSending = true;
    update();
    final text = [
      if (note != null && note.trim().isNotEmpty) note.trim(),
      '🎬 Reels: $link',
    ].join('\n');
    var allOk = true;
    for (final t in selected.values.toList()) {
      try {
        await _service.sendToUser(t.userId, text);
      } catch (_) {
        allOk = false;
      }
    }
    isSending = false;
    update();
    return allOk;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

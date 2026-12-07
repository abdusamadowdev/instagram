/// Хондани бехатари JSON. Номи майдонҳо дар сервер гоҳ фарқ мекунанд
/// (`id` / `postId`), бинобар ин якчанд калидро ба навбат месанҷем.
class JsonReader {
  JsonReader._();

  /// Рӯйхат аз `data`. Ҳам `[...]` ва ҳам `{ "data": [...] }` (paged)-ро мефаҳмад.
  static List<Map<String, dynamic>> list(dynamic data) {
    final value = data is Map && data['data'] is List ? data['data'] : data;
    if (value is! List) return const [];
    return value.whereType<Map<String, dynamic>>().toList();
  }

  static Map<String, dynamic> map(dynamic data) =>
      data is Map<String, dynamic> ? data : const {};

  static String string(Map<String, dynamic> json, List<String> keys) {
    final value = _first(json, keys);
    return value == null ? '' : value.toString();
  }

  static int integer(Map<String, dynamic> json, List<String> keys) {
    final value = _first(json, keys);
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is List) return value.length;
    return int.tryParse('${value ?? ''}') ?? 0;
  }

  static bool boolean(Map<String, dynamic> json, List<String> keys) {
    final value = _first(json, keys);
    if (value is bool) return value;
    if (value is num) return value != 0;
    return '$value'.toLowerCase() == 'true';
  }

  static DateTime? date(Map<String, dynamic> json, List<String> keys) =>
      DateTime.tryParse(string(json, keys));

  /// Рӯйхати сатрҳо, масалан номи расмҳо: `["a.jpg"]` ё `[{"fileName": "a.jpg"}]`.
  static List<String> strings(Map<String, dynamic> json, List<String> keys) {
    final value = _first(json, keys);
    if (value is String) return [value];
    if (value is! List) return const [];
    return value
        .map(
          (item) => item is Map<String, dynamic>
              ? string(item, const [
                  'fileName',
                  'images',
                  'image',
                  'path',
                  'name',
                ])
              : '$item',
        )
        .where((s) => s.isNotEmpty)
        .toList();
  }

  static dynamic _first(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      if (json[key] != null) return json[key];
    }
    return null;
  }
}

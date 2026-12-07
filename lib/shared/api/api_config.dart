/// Танзимоти сервер. Танҳо Team lead иваз мекунад.
class ApiConfig {
  ApiConfig._();

  /// Сервери Instagram (Swagger: /swagger/index.html).
  static const String baseUrl = 'http://31.222.229.253:8003';

  static const Duration timeout = Duration(seconds: 20);

  /// Аз номи файли сервер (`fileName`, `userAvatar`, ...) суроғаи пурраи расм месозад.
  /// Агар сервер аллакай суроғаи пурра диҳад, ҳамонро бармегардонад.
  /// ДИҚҚАТ: пайраҳаи `/images/` бояд дар рӯзи 1 санҷида шавад (TEAM_GUIDE.md, қисми 6).
  static String imageUrl(String? fileName) {
    if (fileName == null || fileName.isEmpty) return '';
    if (fileName.startsWith('http')) return fileName;
    return '$baseUrl/images/$fileName';
  }
}

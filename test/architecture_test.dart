import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Қоидаҳои TEAM_GUIDE.md-ро худкор месанҷад: `flutter test`.
void main() {
  final pagesDir = Directory('lib/pages');
  final importRegex = RegExp(
    r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );

  List<File> dartFiles(String path) =>
      Directory(path)
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();

  String norm(String path) => path.replaceAll('\\', '/');

  String? pageOf(String libRelative) {
    final m = RegExp(r'^pages/([^/]+)/').firstMatch(libRelative);
    return m?.group(1);
  }

  /// Import-ро ба роҳи нисбат ба `lib/` табдил медиҳад.
  String? resolve(File file, String import) {
    if (import.startsWith('package:team3/')) {
      return import.substring('package:team3/'.length);
    }
    if (import.contains(':')) return null; // dart:, package:flutter/ ва ғ.
    final resolved = norm(file.absolute.uri.resolve(import).toFilePath());
    final libRoot = norm(Directory('lib').absolute.path);
    final index = resolved.indexOf('$libRoot/');
    return index < 0 ? null : resolved.substring(index + libRoot.length + 1);
  }

  test('Саҳифаҳо ҳамдигарро import намекунанд (танҳо shared/ ва navigation/app_routes.dart)', () {
    final problems = <String>[];
    for (final file in dartFiles(pagesDir.path)) {
      final own = pageOf(norm(file.path).split('lib/').last)!;
      for (final m in importRegex.allMatches(file.readAsStringSync())) {
        final target = resolve(file, m.group(1)!);
        if (target == null) continue;
        final targetPage = pageOf(target);
        final allowed =
            targetPage == own ||
            target.startsWith('shared/') ||
            target == 'navigation/app_routes.dart';
        if (!allowed) problems.add('${norm(file.path)} -> $target');
      }
    }
    expect(
      problems,
      isEmpty,
      reason: 'Import-и манъшуда:\n${problems.join('\n')}',
    );
  });

  test('shared/ саҳифаҳоро намешиносад', () {
    final problems = <String>[];
    for (final file in dartFiles('lib/shared')) {
      for (final m in importRegex.allMatches(file.readAsStringSync())) {
        final target = resolve(file, m.group(1)!);
        if (target != null &&
            (target.startsWith('pages/') || target.startsWith('navigation/'))) {
          problems.add('${norm(file.path)} -> $target');
        }
      }
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('Дар саҳифаҳо рангҳо танҳо аз AppColors', () {
    final banned = RegExp(
      r'\bColors\.|\bColor\(0x|Color\.fromARGB|Color\.fromRGBO',
    );
    final problems = <String>[];
    for (final file in dartFiles(pagesDir.path)) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (banned.hasMatch(lines[i])) {
          problems.add('${norm(file.path)}:${i + 1}  ${lines[i].trim()}');
        }
      }
    }
    expect(
      problems,
      isEmpty,
      reason: 'AppColors-ро истифода баред:\n${problems.join('\n')}',
    );
  });

  test('Ҳар саҳифа сохтори MVVM дорад', () {
    const folders = ['models', 'services', 'view_models', 'views', 'widgets'];
    final missing = <String>[];
    for (final page in pagesDir.listSync().whereType<Directory>()) {
      for (final f in folders) {
        if (!Directory('${page.path}/$f').existsSync()) {
          missing.add('${norm(page.path)}/$f');
        }
      }
    }
    expect(missing, isEmpty, reason: missing.join('\n'));
  });

  test('Ҳеҷ саҳифа package:http-ро бевосита истифода намебарад', () {
    final problems = dartFiles(pagesDir.path)
        .where((f) => f.readAsStringSync().contains('package:http/'))
        .map((f) => norm(f.path))
        .toList();
    expect(
      problems,
      isEmpty,
      reason: 'Танҳо ApiClient:\n${problems.join('\n')}',
    );
  });
}

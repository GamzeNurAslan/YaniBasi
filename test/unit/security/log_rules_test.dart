import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

List<File> _dartFilesUnderLib() =>
    Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .toList();

void main() {
  test('lib altında print/debugPrint çağrısı yok', () {
    final pattern = RegExp(r'(^|[^\w.])(print|debugPrint)\(');
    final offenders = <String>[];

    for (final file in _dartFilesUnderLib()) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (pattern.hasMatch(lines[i])) {
          offenders.add('${file.path}:${i + 1}');
        }
      }
    }

    expect(offenders, isEmpty);
  });

  test('developer.log yalnızca app_failure.dart içinde ve kDebugMode ile', () {
    final offenders = <String>[];

    for (final file in _dartFilesUnderLib()) {
      final text = file.readAsStringSync();
      if (!text.contains('developer.log(')) continue;
      final path = file.path.replaceAll(r'\', '/');
      if (path != 'lib/core/errors/app_failure.dart' ||
          !text.contains('if (kDebugMode)')) {
        offenders.add(path);
      }
    }

    expect(offenders, isEmpty);
  });

  test('Supabase.initialize debug: false ile çağrılır', () {
    final text = File('lib/app/bootstrap.dart').readAsStringSync();

    expect(text, contains('Supabase.initialize('));
    expect(text, contains('debug: false'));
  });

  test('presentation katmanı hatayı ham metne çevirmez', () {
    final pattern = RegExp(r'\$(e|error)\b|\b(e|error)\.toString\(\)');
    final offenders = <String>[];

    for (final file in _dartFilesUnderLib()) {
      final path = file.path.replaceAll(r'\', '/');
      if (!path.contains('/presentation/')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (pattern.hasMatch(lines[i])) offenders.add('$path:${i + 1}');
      }
    }

    expect(offenders, isEmpty);
  });
}

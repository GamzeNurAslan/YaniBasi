import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/report/data/report_share.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('yanibasi_rapor_test');
    addTearDown(() => dir.delete(recursive: true));
  });

  final bytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46]);

  test('dosya adı yanibasi-rapor-YYYYMMDD.pdf, kişisel veri yok (AC-2)', () {
    expect(
      reportFileName(DateTime(2026, 11, 20)),
      'yanibasi-rapor-20261120.pdf',
    );
    expect(
      reportFileName(DateTime(2026, 1, 5, 23, 59)),
      'yanibasi-rapor-20260105.pdf',
    );
  });

  test('paylaşım sırasında dosya var, bitince silinir (AC-3)', () async {
    String? sharedPath;
    var existedWhileSharing = false;

    await shareReportFile(
      bytes,
      now: DateTime(2026, 11, 20),
      dir: dir,
      share: (path) async {
        sharedPath = path;
        existedWhileSharing = File(path).existsSync();
      },
    );

    expect(existedWhileSharing, isTrue);
    expect(sharedPath, endsWith('yanibasi-rapor-20261120.pdf'));
    expect(File(sharedPath!).existsSync(), isFalse);
  });

  test('paylaşım hata verirse de dosya silinir (AC-3)', () async {
    String? sharedPath;

    await expectLater(
      shareReportFile(
        bytes,
        now: DateTime(2026, 11, 20),
        dir: dir,
        share: (path) async {
          sharedPath = path;
          throw StateError('paylaşım açılamadı');
        },
      ),
      throwsStateError,
    );

    expect(File(sharedPath!).existsSync(), isFalse);
  });
}

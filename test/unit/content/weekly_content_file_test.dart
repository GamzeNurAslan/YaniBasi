import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/dates/calendar_date.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';

/// İçerik doğrulama testi: gerçek dosyayı okur. Hatalı içerik APK'ya girmesin.
void main() {
  final raw = jsonDecode(
    File('assets/content/weekly_tr.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final file = WeeklyContentFile.fromJson(raw);

  test('dosya ayrışır ve şema sürümü 1', () {
    expect(file.schemaVersion, 1);
    expect(CalendarDate.tryParse(file.contentVersion), isNotNull);
  });

  test('en az üç kaynak var; kimlikler benzersiz', () {
    final ids = file.sources.map((s) => s.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(
      ids,
      containsAll([
        'saglik-bakanligi-dobr-2018',
        'who-anc-2016',
        'nhs-week-by-week',
      ]),
    );
  });

  test('her kaynakta https url, başlık, yayıncı var', () {
    for (final s in file.sources) {
      expect(s.url, startsWith('https://'), reason: s.id);
      expect(s.title.trim(), isNotEmpty, reason: s.id);
      expect(s.publisher.trim(), isNotEmpty, reason: s.id);
    }
  });

  test('hafta numaraları benzersiz ve 4–40 aralığında', () {
    final numbers = file.weeks.map((w) => w.week).toList();
    expect(numbers.toSet().length, numbers.length);
    for (final n in numbers) {
      expect(n, inInclusiveRange(4, 40));
    }
  });

  test('yayımlanan her hafta tam, kaynaklı ve incelenmiş', () {
    final sourceIds = file.sources.map((s) => s.id).toSet();
    for (final w in file.weeks.where(
      (w) => w.status == ContentStatus.published,
    )) {
      final reason = 'hafta ${w.week}';
      expect(w.title.trim(), isNotEmpty, reason: reason);
      expect(w.baby.trim(), isNotEmpty, reason: reason);
      expect(w.mother.trim(), isNotEmpty, reason: reason);
      expect(w.sourceIds, isNotEmpty, reason: reason);
      expect(sourceIds.containsAll(w.sourceIds), isTrue, reason: reason);
      expect(w.reviewedBy?.trim() ?? '', isNotEmpty, reason: reason);
      expect(w.reviewedBy, isNot(w.writtenBy), reason: reason);
      expect(w.reviewedOn, isNotNull, reason: reason);
    }
  });

  test('taslaklar dahil her haftada yapı ve tıbbi sınır kuralları', () {
    // content-strategy §5: tanı, tedavi, doz ve değer yorumu yok.
    final forbidden = RegExp(
      r'(?<!\p{L})(normal|yüksek|düşük|riskli|tehlikeli|tanı|tedavi|ilaç|doz)(?!\p{L})',
      unicode: true,
      caseSensitive: false,
    );
    final sourceIds = file.sources.map((s) => s.id).toSet();
    for (final w in file.weeks) {
      final reason = 'hafta ${w.week}';
      expect(w.tips.length, inInclusiveRange(2, 3), reason: reason);
      expect(sourceIds.containsAll(w.sourceIds), isTrue, reason: reason);
      expect(w.sourceIds, isNotEmpty, reason: reason);
      final text = [w.title, w.baby, w.mother, ...w.tips].join(' ');
      expect(forbidden.hasMatch(text), isFalse, reason: reason);
      if (w.status == ContentStatus.draft) {
        expect(
          w.reviewedBy,
          isNull,
          reason: '$reason: taslak incelenmiş değil',
        );
      }
    }
  });

  test('pubspec içerik klasörünü asset olarak tanımlar', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('- assets/content/'),
    );
  });
}

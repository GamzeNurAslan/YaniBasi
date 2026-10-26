import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';

Map<String, dynamic> weekJson({String status = 'published'}) => {
  'week': 12,
  'status': status,
  'title': 'Başlık',
  'baby': 'Bebek',
  'mother': 'Anne',
  'tips': ['Öneri'],
  'source_ids': ['k1'],
  'written_by': 'Yazar',
  'reviewed_by': 'Gözden geçiren',
  'reviewed_on': '2026-11-05',
};

Map<String, dynamic> fileJson(List<Map<String, dynamic>> weeks) => {
  'schema_version': 1,
  'content_version': '2026-10-26',
  'sources': [
    {
      'id': 'k1',
      'title': 'Kaynak',
      'publisher': 'Kurum',
      'url': 'https://example.com',
      'accessed_on': '2026-10-17',
    },
  ],
  'weeks': weeks,
};

void main() {
  test('hafta ayrışır, tarihler yerel gece yarısı', () {
    final w = WeekContent.fromJson(weekJson());
    expect(w.status, ContentStatus.published);
    expect(w.tips, ['Öneri']);
    expect(w.reviewedOn, DateTime(2026, 11, 5));
  });

  test('bilinmeyen status ArgumentError fırlatır', () {
    expect(
      () => WeekContent.fromJson(weekJson(status: 'yayinda')),
      throwsArgumentError,
    );
  });

  test('inceleme alanları boş olabilir (taslak)', () {
    final json = weekJson(status: 'draft')
      ..remove('reviewed_by')
      ..remove('reviewed_on');
    final w = WeekContent.fromJson(json);
    expect(w.reviewedBy, isNull);
    expect(w.reviewedOn, isNull);
  });

  test('publishedWeek taslağı ve olmayan haftayı göstermez', () {
    final file = WeeklyContentFile.fromJson(
      fileJson([weekJson(), weekJson(status: 'draft')..['week'] = 16]),
    );
    expect(file.publishedWeek(12)?.week, 12);
    expect(file.publishedWeek(16), isNull);
    expect(file.publishedWeek(20), isNull);
  });

  test('sourceById kaynağı bulur, yoksa null', () {
    final file = WeeklyContentFile.fromJson(fileJson([]));
    expect(file.sourceById('k1')?.accessedOn, DateTime(2026, 10, 17));
    expect(file.sourceById('yok'), isNull);
  });
}

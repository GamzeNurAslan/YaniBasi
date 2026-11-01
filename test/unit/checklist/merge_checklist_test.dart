import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/checklist/domain/checklist.dart';

const _template = [
  ChecklistTemplateItem(
    key: 'kimlik_karti',
    title: 'Kimlik kartı',
    group: 'belgeler',
  ),
  ChecklistTemplateItem(key: 'sabahlik', title: 'Sabahlık', group: 'anne'),
  ChecklistTemplateItem(key: 'zibin', title: 'Zıbın', group: 'bebek'),
];

void main() {
  test('işaretli anahtarlar isDone, sıra şablondaki gibi', () {
    final entries = mergeChecklist(_template, {'zibin', 'kimlik_karti'});
    expect(
      [for (final e in entries) e.key],
      ['kimlik_karti', 'sabahlik', 'zibin'],
    );
    expect([for (final e in entries) e.isDone], [true, false, true]);
    expect(entries.first.title, 'Kimlik kartı');
    expect(entries.first.group, 'belgeler');
  });

  test('şablonda olmayan anahtar yok sayılır', () {
    final entries = mergeChecklist(_template, {'eski_madde', 'sabahlik'});
    expect(entries, hasLength(3));
    expect(progressOf(entries), (done: 1, total: 3));
  });

  test('hiç işaret yoksa hepsi işaretsiz', () {
    final entries = mergeChecklist(_template, {});
    expect(entries.every((e) => !e.isDone), isTrue);
    expect(progressOf(entries), (done: 0, total: 3));
  });

  test('hepsi işaretliyse ilerleme tam', () {
    final entries = mergeChecklist(_template, {
      'kimlik_karti',
      'sabahlik',
      'zibin',
    });
    expect(progressOf(entries), (done: 3, total: 3));
  });

  test('boş liste: ilerleme 0/0', () {
    expect(progressOf(const []), (done: 0, total: 0));
    expect(mergeChecklist(const [], {'zibin'}), isEmpty);
  });
}

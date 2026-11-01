import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/checklist/domain/checklist.dart';

void main() {
  final raw = jsonDecode(
    File('assets/checklists/hospital_bag_tr.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test(
    'gerçek şablon okunur: liste kimliği, gruplar ve maddeler sırasıyla',
    () {
      final template = ChecklistTemplate.fromJson(raw);
      final groups = (raw['groups'] as List).cast<Map<String, dynamic>>();
      final items = (raw['items'] as List).cast<Map<String, dynamic>>();

      expect(template.listKey, 'hospital_bag');
      expect(template.groupTitles.keys.toList(), [
        for (final g in groups) g['key'],
      ]);
      expect(template.groupTitles['belgeler'], 'Belgeler');
      expect(template.items, hasLength(items.length));
      expect(template.items.first.key, items.first['key']);
      expect(template.items.first.title, items.first['title']);
      expect(template.items.first.group, items.first['group']);
    },
  );

  test('küçük şablon: alanlar doğru eşlenir', () {
    final template = ChecklistTemplate.fromJson({
      'list_key': 'hospital_bag',
      'version': 1,
      'groups': [
        {'key': 'anne', 'title': 'Senin için'},
      ],
      'items': [
        {'key': 'sabahlik', 'title': 'Sabahlık', 'group': 'anne'},
      ],
    });
    expect(template.groupTitles, {'anne': 'Senin için'});
    expect(template.items.single.key, 'sabahlik');
  });
}

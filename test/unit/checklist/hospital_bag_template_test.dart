import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final json = jsonDecode(
    File('assets/checklists/hospital_bag_tr.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final groups = (json['groups'] as List).cast<Map<String, dynamic>>();
  final items = (json['items'] as List).cast<Map<String, dynamic>>();
  final keyPattern = RegExp(r'^[a-z0-9_]+$');

  test('liste kimliği ve sürümü doğru', () {
    expect(json['list_key'], 'hospital_bag');
    expect(json['version'], 1);
  });

  test('madde sayısı 25–35 arasında', () {
    expect(items.length, inInclusiveRange(25, 35));
  });

  test('madde anahtarları benzersiz ve [a-z0-9_] biçiminde', () {
    final keys = [for (final i in items) i['key'] as String];
    expect(keys.toSet().length, keys.length);
    for (final key in keys) {
      expect(keyPattern.hasMatch(key), isTrue, reason: key);
    }
  });

  test('grup anahtarları benzersiz ve biçime uygun', () {
    final keys = [for (final g in groups) g['key'] as String];
    expect(keys.toSet().length, keys.length);
    for (final key in keys) {
      expect(keyPattern.hasMatch(key), isTrue, reason: key);
    }
  });

  test('her maddenin grubu groups içinde ve başlığı dolu', () {
    final groupKeys = {for (final g in groups) g['key'] as String};
    for (final item in items) {
      expect(groupKeys, contains(item['group']), reason: '${item['key']}');
      expect((item['title'] as String).trim(), isNotEmpty);
    }
  });

  test('her grupta en az bir madde var', () {
    for (final g in groups) {
      expect(items.where((i) => i['group'] == g['key']), isNotEmpty);
    }
  });
}

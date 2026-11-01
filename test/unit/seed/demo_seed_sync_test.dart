import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/consent/domain/consent_texts.dart';

/// Demo seed'i uygulamayla aynı anahtarları kullanmalı: şablon veya rıza
/// sürümü değişirse seed de güncellenir.
void main() {
  late String seed;
  late Set<String> templateKeys;

  setUpAll(() {
    seed = File('supabase/seed.sql').readAsStringSync();
    final template = jsonDecode(
      File('assets/checklists/hospital_bag_tr.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    templateKeys = {
      for (final i in (template['items'] as List).cast<Map<String, dynamic>>())
        i['key'] as String,
    };
  });

  test('seed rıza sürümü uygulamadaki sürümle aynı', () {
    expect(seed, contains("'$currentConsentVersion'"));
  });

  test('seed çanta işaretleri şablonda var', () {
    final keys = RegExp(r"'hospital_bag',\s*'([a-z0-9_]+)'")
        .allMatches(seed)
        .map((m) => m.group(1)!)
        .toList();
    expect(keys, isNotEmpty);
    for (final key in keys) {
      expect(templateKeys, contains(key), reason: key);
    }
  });

  test('seed yalnızca @example.com demo hesapları içerir', () {
    final emails = RegExp(r"[\w.+-]+@[\w-]+\.[\w.]+")
        .allMatches(seed)
        .map((m) => m.group(0)!)
        .toSet();
    expect(emails, {'ayse.demo@example.com', 'elif.demo@example.com'});
  });
}

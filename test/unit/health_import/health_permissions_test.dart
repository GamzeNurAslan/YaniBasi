// BT7.H4: manifest yalnızca ADR-007'deki beş Health Connect okuma iznini
// istiyor; yazma, geçmiş ve arka plan izni yok.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Health Connect izinleri yalnızca beş okuma izni', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final permissions = RegExp(
      r'uses-permission android:name="android\.permission\.health\.([A-Z_]+)"',
    ).allMatches(manifest).map((m) => m.group(1)).toSet();

    expect(permissions, {
      'READ_WEIGHT',
      'READ_BLOOD_PRESSURE',
      'READ_BLOOD_GLUCOSE',
      'READ_HEART_RATE',
      'READ_RESTING_HEART_RATE',
    });
    // Küme eşitliği WRITE_*, READ_HEALTH_DATA_IN_BACKGROUND ve
    // READ_HEALTH_DATA_HISTORY izinlerini de dışarıda bırakır (açıklama
    // yorumlarında bu adlar geçebilir; yalnızca uses-permission sayılır).
  });
}

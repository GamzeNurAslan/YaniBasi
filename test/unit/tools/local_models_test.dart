import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/storage/local_store.dart';
import 'package:yanibasi_app/features/tools/domain/local_models.dart';

void main() {
  group('EmergencyContact', () {
    test('numara normalleşir, tel adresi üretilir', () {
      const c = EmergencyContact(name: 'Eşim', phone: '0532 123 45 67');
      expect(c.dialNumber, '05321234567');
      expect(c.telUri.toString(), 'tel:05321234567');
      const intl = EmergencyContact(name: 'A', phone: '+90 532 123 45 67');
      expect(intl.dialNumber, '+905321234567');
    });

    test('doğrulama', () {
      expect(contactNameError(''), isNotNull);
      expect(contactNameError('  '), isNotNull);
      expect(contactNameError('a' * 41), isNotNull);
      expect(contactNameError('Eşim'), isNull);
      expect(contactPhoneError(''), isNotNull);
      expect(contactPhoneError('123456'), isNotNull);
      expect(contactPhoneError('1' * 16), isNotNull);
      expect(contactPhoneError('0532 123 45 67'), isNull);
    });

    test('JSON gidiş dönüş; bozuk veri null', () {
      const c = EmergencyContact(name: 'Eşim', phone: '05321234567');
      final back = EmergencyContact.tryFromJson(c.toJsonString());
      expect(back?.name, 'Eşim');
      expect(back?.phone, '05321234567');
      expect(EmergencyContact.tryFromJson('bozuk{'), isNull);
      expect(EmergencyContact.tryFromJson(null), isNull);
      expect(EmergencyContact.tryFromJson('[1]'), isNull);
    });
  });

  group('BirthPlan', () {
    test('seçim, geri alma, sayaç', () {
      var plan = const BirthPlan();
      plan = plan.choose('companion', 'Eşim').choose('photos', 'İstiyorum');
      expect(plan.answered, 2);
      plan = plan.choose('companion', null);
      expect(plan.answered, 1);
    });

    test('not 500 karakterde kesilir', () {
      final plan = const BirthPlan().withNote('a' * 600);
      expect(plan.note.length, BirthPlan.maxNote);
    });

    test('JSON: geçersiz seçenekler atılır, bozuk veri boş plan', () {
      final plan = BirthPlan.fromJsonString(
        '{"choices":{"companion":"Eşim","photos":"yok böyle"},"note":"n"}',
      );
      expect(plan.choices, {'companion': 'Eşim'});
      expect(plan.note, 'n');
      expect(BirthPlan.fromJsonString('x{').answered, 0);
      expect(BirthPlan.fromJsonString(null).note, '');
      final round = BirthPlan.fromJsonString(
        const BirthPlan(choices: {'skin': 'Doktorumla konuşacağım'})
            .toJsonString(),
      );
      expect(round.choices['skin'], 'Doktorumla konuşacağım');
    });
  });

  group('WaterState', () {
    test('gün değişince sayı sıfırlanır', () {
      var w = const WaterState().add('2026-11-29', 1).add('2026-11-29', 1);
      expect(w.countFor('2026-11-29'), 2);
      expect(w.countFor('2026-11-30'), 0);
      w = w.add('2026-11-30', 1);
      expect(w.countFor('2026-11-30'), 1);
    });

    test('sayı 0 altına inmez; hedef 1-20 arasında kalır', () {
      final w = const WaterState().add('d', -3);
      expect(w.countFor('d'), 0);
      expect(w.withGoal(0).goal, 1);
      expect(w.withGoal(99).goal, 20);
      expect(const WaterState().goal, 8);
    });

    test('JSON gidiş dönüş ve bozuk veri', () {
      final w = const WaterState().add('d', 3).withGoal(10);
      final back = WaterState.fromJsonString(w.toJsonString());
      expect(back.countFor('d'), 3);
      expect(back.goal, 10);
      expect(WaterState.fromJsonString('x{').goal, 8);
    });
  });

  group('RoutineState', () {
    test('ekle, işaretle, sil', () {
      var r = const RoutineState().add('Yürüyüş').add('Vitamin');
      expect(r.items.map((e) => e.title), ['Yürüyüş', 'Vitamin']);
      r = r.toggle('d1', 1);
      expect(r.doneFor('d1'), {1});
      expect(r.doneFor('d2'), isEmpty);
      r = r.toggle('d1', 1);
      expect(r.doneFor('d1'), isEmpty);
      r = r.toggle('d1', 2).remove(2);
      expect(r.items, hasLength(1));
      expect(r.doneFor('d1'), isEmpty);
    });

    test('boş, uzun ve fazla madde eklenmez', () {
      var r = const RoutineState();
      expect(r.add('  ').items, isEmpty);
      expect(r.add('a' * 41).items, isEmpty);
      for (var i = 0; i < 20; i++) {
        r = r.add('m$i');
      }
      expect(r.items, hasLength(RoutineState.maxItems));
    });

    test('JSON gidiş dönüş', () {
      final r = const RoutineState().add('A').add('B').toggle('d', 2);
      final back = RoutineState.fromJsonString(r.toJsonString());
      expect(back.items.map((e) => e.title), ['A', 'B']);
      expect(back.doneFor('d'), {2});
      expect(RoutineState.fromJsonString('x{').items, isEmpty);
    });
  });

  group('BabyNamesState', () {
    test('ekle, aynı ismi iki kez ekleme, favoriler önce', () {
      var s = const BabyNamesState().add('Elif').add('elif').add('Defne');
      expect(s.names, hasLength(2));
      s = s.toggleFavorite('Defne');
      expect(s.sorted.first.name, 'Defne');
      s = s.remove('Defne');
      expect(s.names.single.name, 'Elif');
    });

    test('sınırlar ve bozuk veri', () {
      expect(const BabyNamesState().add('').names, isEmpty);
      expect(const BabyNamesState().add('a' * 31).names, isEmpty);
      expect(BabyNamesState.fromJsonString('x{').names, isEmpty);
      final back = BabyNamesState.fromJsonString(
        const BabyNamesState().add('Ada').toggleFavorite('Ada').toJsonString(),
      );
      expect(back.names.single.favorite, isTrue);
    });
  });

  group('LocalStore', () {
    test(
      'bellek deposu yazar, okur, siler; anahtar kullanıcıya özeldir',
      () async {
        final store = InMemoryLocalStore();
        await store.write(userKey('a', 'x'), '1');
        expect(await store.read(userKey('a', 'x')), '1');
        expect(await store.read(userKey('b', 'x')), isNull);
        await store.remove(userKey('a', 'x'));
        expect(await store.read(userKey('a', 'x')), isNull);
      },
    );

    test('dosya deposu yeniden açılınca veriyi korur', () async {
      final dir = await Directory.systemTemp.createTemp('yanibasi_store');
      addTearDown(() => dir.delete(recursive: true));
      final first = FileLocalStore(directory: () async => dir);
      await first.write('k', 'v');
      final second = FileLocalStore(directory: () async => dir);
      expect(await second.read('k'), 'v');
      await second.remove('k');
      expect(
        await FileLocalStore(directory: () async => dir).read('k'),
        isNull,
      );
    });

    test('dosya kullanılamazsa bellek deposuna düşer, çökmez', () async {
      final store = FileLocalStore(
        directory: () async => throw UnsupportedError('web'),
      );
      await store.write('k', 'v');
      expect(await store.read('k'), 'v');
    });

    test('bozuk dosya boş depo sayılır', () async {
      final dir = await Directory.systemTemp.createTemp('yanibasi_store');
      addTearDown(() => dir.delete(recursive: true));
      await File('${dir.path}/yanibasi_local.json').writeAsString('{bozuk');
      final store = FileLocalStore(directory: () async => dir);
      expect(await store.read('k'), isNull);
      await store.write('k', 'v');
      expect(await store.read('k'), 'v');
    });
  });
}

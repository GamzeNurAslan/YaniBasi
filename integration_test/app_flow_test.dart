import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yanibasi_app/app/app.dart';
import 'package:yanibasi_app/app/bootstrap.dart';
import 'package:yanibasi_app/app/redirect.dart';
import 'package:yanibasi_app/app/router.dart'
    show consentGateProvider, pregnancyGateProvider;
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_question_repository.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/pregnancy/domain/gestational_age.dart';

import 'helpers/local_only.dart';

const _password = 'Test1234!';
final _now = DateTime(2026, 11, 1, 10);

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 50; attempt++) {
    if (finder.evaluate().isNotEmpty) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
  expect(finder, findsOneWidget);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
}

Future<void> _enter(WidgetTester tester, Finder finder, String value) async {
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
  await tester.pump();
}

/// Yerel Supabase'de e-posta onayı kapalı olmalıdır. Kayıttan sonra çıkıp
/// tekrar giriş yapılması, E1/E8'deki iki oturum adımını ayrı ayrı kanıtlar.
Future<void> _registerAndSignIn(
  WidgetTester tester, {
  required SupabaseClient client,
  required String email,
  required String displayName,
}) async {
  await _waitFor(tester, find.text('Hoş geldin'));
  await _tap(tester, find.text('Hesabın yok mu? Kayıt ol'));
  await _waitFor(tester, find.text('Hesap oluştur'));

  await _enter(tester, find.bySemanticsLabel('Ad'), displayName);
  await _enter(tester, find.bySemanticsLabel('E-posta'), email);
  await _enter(tester, find.bySemanticsLabel('Şifre').first, _password);
  await _enter(tester, find.bySemanticsLabel('Şifre tekrar'), _password);
  await _tap(tester, find.text('Kayıt ol'));
  await _waitFor(tester, find.text('Sağlık verilerinin işlenmesi'));

  await client.auth.signOut();
  await _waitFor(tester, find.text('Hoş geldin'));
  await _enter(tester, find.bySemanticsLabel('E-posta'), email);
  await _enter(tester, find.bySemanticsLabel('Şifre'), _password);
  await _tap(tester, find.text('Giriş yap'));
  await _waitFor(tester, find.text('Sağlık verilerinin işlenmesi'));
}

Future<void> _acceptConsent(WidgetTester tester) async {
  await _tap(tester, find.byType(Checkbox));
  await _tap(tester, find.text('Onayla'));
  await _waitFor(tester, find.text('Hoş geldin, birlikte başlayalım'));
}

Future<void> _addPregnancy(WidgetTester tester) async {
  await _tap(tester, find.text('Son adet tarihi'));
  await _waitFor(tester, find.text('Tamam'));
  // Tarih seçici [_now]'ın gününü açar; sabit saat ile tarih aynıdır.
  await _tap(tester, find.text('Tamam'));
  await _tap(tester, find.text('Başla'));
}

Future<void> _addMeasurements(WidgetTester tester) async {
  await _tap(tester, find.text('Takip'));
  await _waitFor(tester, find.byTooltip('Ölçüm ekle'));

  await _tap(tester, find.byTooltip('Ölçüm ekle'));
  await _waitFor(tester, find.text('Ölçüm ekle'));
  await _enter(tester, _field('Kilo (kg)'), '65,5');
  await _tap(tester, find.text('Kaydet'));
  await _waitFor(tester, find.byTooltip('Ölçüm ekle'));

  await _tap(tester, find.byTooltip('Ölçüm ekle'));
  await _waitFor(tester, find.text('Tansiyon'));
  await _tap(tester, find.text('Tansiyon'));
  await _enter(tester, _field('Büyük tansiyon (mmHg)'), '120');
  await _enter(tester, _field('Küçük tansiyon (mmHg)'), '80');
  await _tap(tester, find.text('Kaydet'));
  await _waitFor(tester, find.byTooltip('Ölçüm ekle'));
}

Future<void> _addAppointmentAndQuestions(WidgetTester tester) async {
  await _tap(tester, find.text('Randevular'));
  await _waitFor(tester, find.byTooltip('Randevu ekle'));
  await _tap(tester, find.byTooltip('Randevu ekle'));
  await _waitFor(tester, find.text('Randevu ekle'));
  await _enter(tester, _field('Başlık'), 'E2E kontrolü');
  await _tap(tester, find.text('Kaydet'));
  await _waitFor(tester, find.text('Randevu'));
  // Başlık hemen çizilir; soru sağlayıcısı ise ayrı olarak yüklendiği için
  // alan görünene dek beklenir.
  await _waitFor(tester, find.byType(TextFormField));

  final questionField = find.byType(TextFormField);
  await _enter(tester, questionField, 'Demir değerim nasıl?');
  await _tap(tester, find.text('Ekle'));
  await _waitFor(tester, find.text('Demir değerim nasıl?'));
  await _enter(tester, questionField, 'Hangi belirtileri izlemeliyim?');
  await _tap(tester, find.text('Ekle'));
  await _waitFor(tester, find.text('Hangi belirtileri izlemeliyim?'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('E1–E8: yerel Supabase ile çekirdek kullanıcı akışı', (
    tester,
  ) async {
    requireLocalSupabase();

    final overrides = [clockProvider.overrideWithValue(FixedClock(_now))];
    await bootstrap(overrides: overrides);
    await _waitFor(tester, find.byType(MaterialApp));

    final client = Supabase.instance.client;
    await client.auth.signOut();
    await _waitFor(tester, find.text('Hoş geldin'));

    final stamp = DateTime.now().microsecondsSinceEpoch;
    final emailA = 'a.$stamp@example.com';

    // E1: A kayıt olur, yeniden giriş yapar ve rızayı verir.
    await _registerAndSignIn(
      tester,
      client: client,
      email: emailA,
      displayName: 'E2E A',
    );
    await _acceptConsent(tester);

    // E2: A sabit SAT ile gebelik oluşturur.
    await _addPregnancy(tester);

    // E3: Ana sayfadaki hafta ve TDT, aynı saf hesapla eşleşir.
    final expected = calculateGestationalAge(lmpDate: _now, today: _now);
    await _waitFor(
      tester,
      find.text('${expected.weeks} hafta ${expected.days} gün'),
    );
    expect(
      find.text(
        'Tahmini doğum tarihi: '
        '${DateFormat('d MMMM y', 'tr_TR').format(expected.edd)}',
      ),
      findsOneWidget,
    );

    // E4: A iki türde ölçüm ekler ve ikisi listelenir.
    await _addMeasurements(tester);
    final measurementRepository = MeasurementRepository(client);
    final measurements = await measurementRepository.list();
    expect(measurements, hasLength(2));
    expect(
      measurements.map((measurement) => measurement.type),
      containsAll(<MeasurementType>[
        MeasurementType.weight,
        MeasurementType.bloodPressure,
      ]),
    );
    final aMeasurementId = measurements
        .firstWhere((measurement) => measurement.type == MeasurementType.weight)
        .id;

    // E5: A randevu ve iki soru ekler.
    await _addAppointmentAndQuestions(tester);
    final appointmentRepository = AppointmentRepository(client);
    final appointments = await appointmentRepository.listUpcoming(now: _now);
    final appointment = appointments.singleWhere(
      (item) => item.title == 'E2E kontrolü',
    );
    final questions = await AppointmentQuestionRepository(client)
        .list(appointment.id);
    expect(questions, hasLength(2));

    // E6: Gerçek işlem yeniden başlatması yerine testte uygulama yeniden
    // pump edilir. Yeni auth akışı ilk olayını yayınlayana kadar router'ın
    // açılışta kalmaması için oturum kapısı sabitlenir; gerçek Supabase
    // oturumunun devam ettiği ayrıca doğrulanır.
    final restartOverrides = [
      ...overrides,
      sessionStatusProvider.overrideWithValue(SessionStatus.signedIn),
      consentGateProvider.overrideWithValue(ConsentGate.given),
      pregnancyGateProvider.overrideWithValue(PregnancyGate.active),
    ];
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('e6-restarted-app'),
        overrides: restartOverrides,
        child: const YanibasiApp(),
      ),
    );
    await _waitFor(
      tester,
      find.text('${expected.weeks} hafta ${expected.days} gün'),
    );
    expect(client.auth.currentSession, isNotNull);
    expect(await measurementRepository.list(), hasLength(2));
    expect(await appointmentRepository.listUpcoming(now: _now), hasLength(1));

    // E7: A arayüzden çıkış yapar ve giriş ekranına döner.
    await _tap(tester, find.text('Profil'));
    await _waitFor(tester, find.text('Profil'));
    await _tap(tester, find.text('Çıkış yap'));
    await _waitFor(tester, find.text('Çıkış yapmak istiyor musun?'));
    await _tap(tester, find.text('Çıkış yap').last);
    expect(client.auth.currentSession, isNull);
    // E6 için kullanılan sabit oturum kapısını kaldırınca normal yönlendirme
    // oturumsuz kullanıcının giriş ekranına dönmesini sağlar.
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('e7-signed-out-app'),
        overrides: overrides,
        child: const YanibasiApp(),
      ),
    );
    await _waitFor(tester, find.text('Hoş geldin'));

    // E8: B'nin yeni oturumunda A'nın verileri görünmez; ham select de boş.
    final emailB = 'b.$stamp@example.com';
    await _registerAndSignIn(
      tester,
      client: client,
      email: emailB,
      displayName: 'E2E B',
    );
    await _acceptConsent(tester);

    final foreignMeasurement = await client
        .from('health_measurements')
        .select('id')
        .eq('id', aMeasurementId);
    expect(foreignMeasurement, isEmpty);
    expect(await measurementRepository.list(), isEmpty);
    expect(await appointmentRepository.listUpcoming(now: _now), isEmpty);
  });
}

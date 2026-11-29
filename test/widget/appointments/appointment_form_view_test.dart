import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_form_view.dart';

import '../../helpers/finders.dart';

final now = DateTime(2026, 11, 1, 10);

Widget host(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  locale: const Locale('tr', 'TR'),
  supportedLocales: const [Locale('tr', 'TR')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: Scaffold(body: child),
);

AppointmentFormView form(
  List<AppointmentInput> sink, {
  AppointmentInput? initial,
  bool notificationsDenied = false,
  String? errorMessage,
}) => AppointmentFormView(
  now: now,
  pregnancyId: 'p1',
  initial: initial,
  notificationsDenied: notificationsDenied,
  errorMessage: errorMessage,
  onSubmit: (input) async => sink.add(input),
);

AppointmentInput initial({int? reminder}) => AppointmentInput(
  pregnancyId: 'p1',
  title: 'Kontrol',
  scheduledAt: DateTime(2026, 11, 12, 14),
  reminderOffsetMinutes: reminder,
);

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  setUp(() {});

  testWidgets(
    'YT8: hatırlatma seçilince bildirim zamanı yazılır (sabit saat)',
    (tester) async {
      tester.view.physicalSize = const Size(360, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host(form([], initial: initial())));
      expect(find.textContaining('Bildirim:'), findsNothing);
      await tester.tap(find.text('1 gün önce'));
      await tester.pump();
      expect(find.text('Bildirim: 11 Kasım Çarşamba, 14:00'), findsOneWidget);
      await tester.tap(find.text('1 saat önce'));
      await tester.pump();
      expect(find.text('Bildirim: 12 Kasım Perşembe, 13:00'), findsOneWidget);
    },
  );

  testWidgets('YT8: hazır başlık çipi alana yazar ve kaydedilir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final sink = <AppointmentInput>[];
    await tester.pumpWidget(host(form(sink)));
    await tester.tap(find.text('Kan tahlili'));
    await tester.pump();
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(sink.single.title, 'Kan tahlili');
  });

  Future<void> bigScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('14:00 görünür ve aynı yerel saat gönderilir', (tester) async {
    await bigScreen(tester);
    final sink = <AppointmentInput>[];
    await tester.pumpWidget(host(form(sink, initial: initial())));
    expect(find.text('14:00'), findsOneWidget);
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(sink, hasLength(1));
    expect(sink.single.scheduledAt, DateTime(2026, 11, 12, 14));
    expect(sink.single.title, 'Kontrol');
    expect(sink.single.pregnancyId, 'p1');
    expect(sink.single.doctorName, isNull);
  });

  testWidgets('boş başlık kaydedilmez', (tester) async {
    await bigScreen(tester);
    final sink = <AppointmentInput>[];
    await tester.pumpWidget(host(form(sink)));
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(find.text('Bu alanı doldur.'), findsOneWidget);
    expect(sink, isEmpty);
  });

  testWidgets('uzun başlık ve not kaydedilmez', (tester) async {
    await bigScreen(tester);
    final sink = <AppointmentInput>[];
    await tester.pumpWidget(host(form(sink, initial: initial())));
    await tester.enterText(labeledField('Başlık'), 'a' * 121);
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(find.text('Başlık en fazla 120 karakter olabilir.'), findsOneWidget);
    expect(sink, isEmpty);
  });

  testWidgets('geçmiş tarih uyarı verir ama kaydı engellemez', (tester) async {
    await bigScreen(tester);
    final sink = <AppointmentInput>[];
    final past = AppointmentInput(
      pregnancyId: 'p1',
      title: 'Eski',
      scheduledAt: DateTime(2026, 10, 1, 9),
    );
    await tester.pumpWidget(host(form(sink, initial: past)));
    expect(
      find.text(
        'Bu tarih geçmişte. Geçmiş bir randevuyu kaydediyorsan sorun yok.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(sink, hasLength(1));
  });

  testWidgets('hatırlatma seçimi dakikaya çevrilir, açıklama görünür', (
    tester,
  ) async {
    await bigScreen(tester);
    final sink = <AppointmentInput>[];
    await tester.pumpWidget(host(form(sink, initial: initial())));
    expect(find.text('Hatırlatma yaklaşık zamanda gelir.'), findsOneWidget);
    await tester.tap(find.text('Yok'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 gün önce').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(sink.single.reminderOffsetMinutes, 1440);
  });

  testWidgets('bildirim izni kapalıyken bilgi kutusu görünür', (tester) async {
    await bigScreen(tester);
    const text =
        'Bildirim izni kapalı; hatırlatma gönderilemez. Ayarlardan açabilirsin.';
    await tester.pumpWidget(host(form([], notificationsDenied: true)));
    expect(find.text(text), findsOneWidget);
    await tester.pumpWidget(host(form([])));
    expect(find.text(text), findsNothing);
  });

  testWidgets('errorMessage gösterilir', (tester) async {
    await bigScreen(tester);
    await tester.pumpWidget(host(form([], errorMessage: 'Kaydedilemedi.')));
    expect(find.text('Kaydedilemedi.'), findsOneWidget);
  });
}

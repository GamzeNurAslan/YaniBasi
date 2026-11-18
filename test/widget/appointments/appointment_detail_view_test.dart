import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_detail_view.dart';

Appointment appt({
  AppointmentStatus status = AppointmentStatus.planned,
  String? notes = 'Aç gel',
}) => Appointment(
  id: 'a1',
  pregnancyId: 'p1',
  title: 'Kontrol',
  scheduledAt: DateTime(2026, 11, 12, 14),
  status: status,
  doctorName: 'Dr. Deneme',
  location: 'Poliklinik 3',
  notes: notes,
  reminderOffsetMinutes: 1440,
);

class Calls {
  int edited = 0;
  int deleted = 0;
  final statuses = <AppointmentStatus>[];
}

Widget host(Calls calls, Appointment appointment) => MaterialApp(
  theme: buildAppTheme(),
  locale: const Locale('tr', 'TR'),
  supportedLocales: const [Locale('tr', 'TR')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: MediaQuery(
    data: const MediaQueryData(
      size: Size(360, 800),
      textScaler: TextScaler.linear(1.3),
    ),
    child: Scaffold(
      body: AppointmentDetailView(
        appointment: appointment,
        questionsSection: const Text('SORULAR'),
        onEdit: () => calls.edited++,
        onChangeStatus: (s) async => calls.statuses.add(s),
        onDelete: () async => calls.deleted++,
      ),
    ),
  ),
);

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  setUp(() {});

  Future<void> bigScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('bilgiler, 14:00 ve sorular bölümü görünür', (tester) async {
    await bigScreen(tester);
    await tester.pumpWidget(host(Calls(), appt()));
    expect(find.text('Kontrol'), findsOneWidget);
    expect(find.textContaining('14:00'), findsOneWidget);
    expect(find.text('Dr. Deneme'), findsOneWidget);
    expect(find.text('Poliklinik 3'), findsOneWidget);
    expect(find.text('Aç gel'), findsOneWidget);
    expect(find.text('Hatırlatma: 1 gün önce'), findsOneWidget);
    expect(find.text('SORULAR'), findsOneWidget);
  });

  testWidgets('tamamlandı: Vazgeç çağırmaz, onay çağırır', (tester) async {
    await bigScreen(tester);
    final calls = Calls();
    await tester.pumpWidget(host(calls, appt()));
    await tester.tap(find.text('Tamamlandı olarak işaretle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(calls.statuses, isEmpty);
    await tester.tap(find.text('Tamamlandı olarak işaretle'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bu randevuyu tamamlandı olarak işaretlemek istiyor musun?'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'İşaretle'));
    await tester.pumpAndSettle();
    expect(calls.statuses, [AppointmentStatus.completed]);
  });

  testWidgets('iptal et: belge metni ve "İptal et" onayı', (tester) async {
    await bigScreen(tester);
    final calls = Calls();
    await tester.pumpWidget(host(calls, appt()));
    await tester.tap(find.text('İptal et'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bu randevuyu iptal etmek istiyor musun?'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'İptal et'));
    await tester.pumpAndSettle();
    expect(calls.statuses, [AppointmentStatus.cancelled]);
  });

  testWidgets('silme: uyarı metni, Vazgeç ve onay', (tester) async {
    await bigScreen(tester);
    final calls = Calls();
    await tester.pumpWidget(host(calls, appt()));
    await tester.tap(find.widgetWithText(TextButton, 'Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Randevu ve soruları silinecek.'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(calls.deleted, 0);
    await tester.tap(find.widgetWithText(TextButton, 'Sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
    await tester.pumpAndSettle();
    expect(calls.deleted, 1);
  });

  testWidgets('düzenle onEdit çağırır', (tester) async {
    await bigScreen(tester);
    final calls = Calls();
    await tester.pumpWidget(host(calls, appt()));
    await tester.tap(find.text('Düzenle'));
    expect(calls.edited, 1);
  });

  testWidgets('not yoksa "Randevu notu ekle" düzenlemeyi açar (GC6.1)', (
    tester,
  ) async {
    await bigScreen(tester);
    final calls = Calls();
    await tester.pumpWidget(host(calls, appt(notes: null)));
    await tester.tap(find.text('Randevu notu ekle'));
    expect(calls.edited, 1);

    await tester.pumpWidget(host(calls, appt()));
    expect(find.text('Randevu notu ekle'), findsNothing);
    expect(find.text('Aç gel'), findsOneWidget);
  });

  testWidgets('iptal edilmişte durum düğmeleri yok', (tester) async {
    await bigScreen(tester);
    await tester.pumpWidget(
      host(Calls(), appt(status: AppointmentStatus.cancelled)),
    );
    expect(find.text('İptal edildi'), findsOneWidget);
    expect(find.text('Tamamlandı olarak işaretle'), findsNothing);
    expect(find.text('İptal et'), findsNothing);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_list_view.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_status_badge.dart';

Appointment appt(
  String id,
  String title, {
  AppointmentStatus status = AppointmentStatus.planned,
  DateTime? at,
}) => Appointment(
  id: id,
  pregnancyId: 'p1',
  title: title,
  scheduledAt: at ?? DateTime(2026, 11, 12, 14),
  status: status,
);

Widget host(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  locale: const Locale('tr', 'TR'),
  supportedLocales: const [Locale('tr', 'TR')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: MediaQuery(
    data: const MediaQueryData(
      size: Size(360, 800),
      textScaler: TextScaler.linear(1.3),
    ),
    child: Scaffold(body: child),
  ),
);

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));
  group('YT8', yt8Testleri);

  testWidgets('bölümler, 14:00 ve durum rozetleri görünür', (tester) async {
    await tester.pumpWidget(
      host(
        AppointmentListView(
          upcoming: [appt('a1', 'Kontrol')],
          past: [
            appt('a2', 'Eski', status: AppointmentStatus.completed),
            appt('a3', 'Vazgeçilen', status: AppointmentStatus.cancelled),
          ],
          onOpen: (_) {},
          onAdd: () {},
        ),
      ),
    );
    expect(find.text('Yaklaşan 1'), findsOneWidget);
    expect(find.text('Geçmiş 2'), findsOneWidget);
    expect(find.text('Planlandı'), findsOneWidget);
    expect(find.text('Tamamlandı'), findsOneWidget);
    expect(find.text('İptal edildi'), findsOneWidget);
    expect(find.textContaining('14:00'), findsWidgets);
  });

  testWidgets('dokunma onOpen çağırır', (tester) async {
    Appointment? opened;
    await tester.pumpWidget(
      host(
        AppointmentListView(
          upcoming: [appt('a1', 'Kontrol')],
          past: const [],
          onOpen: (a) => opened = a,
          onAdd: () {},
        ),
      ),
    );
    await tester.tap(find.text('Kontrol'));
    expect(opened?.id, 'a1');
  });

  testWidgets('geçmiş boşken "Geçmiş randevun yok." (GC6.1)', (tester) async {
    await tester.pumpWidget(
      host(
        AppointmentListView(
          upcoming: [appt('a1', 'Yeni')],
          past: const [],
          onOpen: (_) {},
          onAdd: () {},
        ),
      ),
    );
    expect(find.text('Geçmiş 0'), findsOneWidget);
    expect(find.text('Geçmiş randevun yok.'), findsOneWidget);
  });

  testWidgets('yaklaşan boşken mesaj', (tester) async {
    await tester.pumpWidget(
      host(
        AppointmentListView(
          upcoming: const [],
          past: [appt('a2', 'Eski', status: AppointmentStatus.completed)],
          onOpen: (_) {},
          onAdd: () {},
        ),
      ),
    );
    expect(find.text('Yaklaşan randevun yok.'), findsOneWidget);
    expect(find.text('Geçmiş 1'), findsOneWidget);
  });

  testWidgets('boş durum ve ekleme', (tester) async {
    var added = 0;
    await tester.pumpWidget(
      host(
        AppointmentListView(
          upcoming: const [],
          past: const [],
          onOpen: (_) {},
          onAdd: () => added++,
        ),
      ),
    );
    expect(
      find.text(
        'Henüz randevu eklemedin. İlk randevunu eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Randevu ekle'));
    expect(added, 1);
  });
}

void yt8Testleri() {
  test('göreli gün: bugün, yarın, n gün sonra', () {
    final today = DateTime(2026, 11, 29);
    expect(
      AppointmentListView.relativeDay(DateTime(2026, 11, 29, 9), today),
      'Bugün',
    );
    expect(
      AppointmentListView.relativeDay(DateTime(2026, 11, 30, 9), today),
      'Yarın',
    );
    expect(
      AppointmentListView.relativeDay(DateTime(2026, 12, 3, 10, 30), today),
      '4 gün sonra',
    );
  });

  testWidgets('mini takvim, en yakın kartta soru sayısı, Geçmiş sekmesi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(
        AppointmentListView(
          today: DateTime(2026, 11, 29),
          nextQuestionCount: 3,
          upcoming: [appt('a1', 'Kontrol', at: DateTime(2026, 12, 3, 10, 30))],
          past: [
            for (var i = 1; i <= 4; i++)
              appt(
                'p$i',
                'Eski $i',
                status: AppointmentStatus.completed,
                at: DateTime(2026, 10, i, 9),
              ),
          ],
          onOpen: (_) {},
          onAdd: () {},
        ),
      ),
    );
    expect(find.bySemanticsLabel('29, bugün'), findsOneWidget);
    expect(find.bySemanticsLabel('3, randevu var'), findsOneWidget);
    expect(find.text('4 gün sonra'), findsOneWidget);
    expect(find.text('3 soru hazır'), findsOneWidget);
    // "Son geçenler" en fazla üç kayıt.
    expect(find.text('SON GEÇENLER'), findsOneWidget);
    expect(find.text('Eski 4'), findsNothing);

    await tester.tap(find.text('Geçmiş 4'));
    await tester.pumpAndSettle();
    expect(find.text('Eski 4'), findsOneWidget);
    expect(find.text('Kontrol'), findsNothing);
  });

  testWidgets('durum rozeti ikon + kelime', (tester) async {
    await tester.pumpWidget(
      host(
        const Column(
          children: [
            AppointmentStatusBadge(status: AppointmentStatus.planned),
            AppointmentStatusBadge(status: AppointmentStatus.completed),
            AppointmentStatusBadge(status: AppointmentStatus.cancelled),
          ],
        ),
      ),
    );
    expect(find.byIcon(Icons.schedule), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.text('Planlandı'), findsOneWidget);
    expect(find.text('Tamamlandı'), findsOneWidget);
    expect(find.text('İptal edildi'), findsOneWidget);
  });
}

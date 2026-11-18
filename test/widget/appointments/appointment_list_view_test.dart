import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_list_view.dart';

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
    expect(find.text('Yaklaşan'), findsOneWidget);
    expect(find.text('Geçmiş'), findsOneWidget);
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
    expect(find.text('Geçmiş'), findsOneWidget);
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
    expect(find.text('Geçmiş'), findsOneWidget);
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

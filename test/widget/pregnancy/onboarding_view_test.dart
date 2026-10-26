import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/dates/calendar_date.dart';
import 'package:yanibasi_app/features/pregnancy/presentation/onboarding_view.dart';

final today = DateTime(2026, 10, 26);
DateTime day(int offset) => CalendarDate.addDays(today, offset);

const emptyDatesError =
    'Son adet tarihini ya da doktorunun verdiği tahmini doğum tarihini gir.';

Widget host(OnboardingView view) {
  return MaterialApp(
    theme: buildAppTheme(),
    locale: const Locale('tr', 'TR'),
    supportedLocales: const [Locale('tr', 'TR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 640),
        textScaler: TextScaler.linear(1.3),
      ),
      child: Scaffold(body: view),
    ),
  );
}

Future<void> tapSubmit(WidgetTester tester, [String label = 'Başla']) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pump();
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('boş form gönderilmez, hata metinleri görünür', (tester) async {
    final calls = <OnboardingInput>[];
    await tester.pumpWidget(
      host(OnboardingView(today: today, onSubmit: (i) async => calls.add(i))),
    );
    expect(find.text('Hoş geldin, birlikte başlayalım'), findsOneWidget);
    await tapSubmit(tester);
    expect(find.text('Adını yaz.'), findsOneWidget);
    expect(find.text(emptyDatesError), findsOneWidget);
    expect(calls, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('geçerli SAT ile onSubmit doğru girdiyle çağrılır', (
    tester,
  ) async {
    final calls = <OnboardingInput>[];
    await tester.pumpWidget(
      host(
        OnboardingView(
          today: today,
          initialDisplayName: '  Ayşe ',
          initialLmpDate: day(-60),
          onSubmit: (i) async => calls.add(i),
        ),
      ),
    );
    expect(find.text('27 Ağustos 2026'), findsOneWidget);
    await tapSubmit(tester);
    expect(calls, hasLength(1));
    expect(calls.single.displayName, 'Ayşe');
    expect(calls.single.lmpDate, day(-60));
    expect(calls.single.doctorDueDate, isNull);
  });

  testWidgets('ad boşsa gönderilmez', (tester) async {
    final calls = <OnboardingInput>[];
    await tester.pumpWidget(
      host(
        OnboardingView(
          today: today,
          initialLmpDate: day(-60),
          onSubmit: (i) async => calls.add(i),
        ),
      ),
    );
    await tapSubmit(tester);
    expect(find.text('Adını yaz.'), findsOneWidget);
    expect(calls, isEmpty);
  });

  testWidgets('gelecek SAT hata verir, gönderilmez', (tester) async {
    final calls = <OnboardingInput>[];
    await tester.pumpWidget(
      host(
        OnboardingView(
          today: today,
          initialDisplayName: 'Ayşe',
          initialLmpDate: day(1),
          onSubmit: (i) async => calls.add(i),
        ),
      ),
    );
    await tapSubmit(tester);
    expect(find.text('Son adet tarihi bugünden sonra olamaz.'), findsOneWidget);
    expect(calls, isEmpty);
  });

  testWidgets('SAT seçicisi bugünden sonrasına izin vermez', (tester) async {
    await tester.pumpWidget(
      host(OnboardingView(today: today, onSubmit: (_) async {})),
    );
    await tester.tap(find.text('Son adet tarihi'));
    await tester.pumpAndSettle();
    final picker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(picker.lastDate, today);
    expect(picker.firstDate, day(-300));
  });

  testWidgets('TDT seçicisi −28 / +280 gün aralığında', (tester) async {
    await tester.pumpWidget(
      host(OnboardingView(today: today, onSubmit: (_) async {})),
    );
    await tester.tap(find.text('Doktorumun verdiği tahmini doğum tarihi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tahmini doğum tarihi'));
    await tester.pumpAndSettle();
    final picker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(picker.firstDate, day(-28));
    expect(picker.lastDate, day(280));
  });

  testWidgets('seçiciden tarih seçilince gösterilir ve gönderilir', (
    tester,
  ) async {
    final calls = <OnboardingInput>[];
    await tester.pumpWidget(
      host(
        OnboardingView(
          today: today,
          initialDisplayName: 'Ayşe',
          onSubmit: (i) async => calls.add(i),
        ),
      ),
    );
    await tester.tap(find.text('Son adet tarihi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(find.text('5 Ekim 2026'), findsOneWidget);
    await tapSubmit(tester);
    expect(calls.single.lmpDate, DateTime(2026, 10, 5));
  });

  testWidgets('TDT seçiliyken yalnızca TDT gönderilir', (tester) async {
    final calls = <OnboardingInput>[];
    await tester.pumpWidget(
      host(
        OnboardingView(
          today: today,
          initialDisplayName: 'Ayşe',
          initialLmpDate: day(-60),
          initialDoctorDueDate: day(200),
          onSubmit: (i) async => calls.add(i),
        ),
      ),
    );
    await tester.tap(find.text('Doktorumun verdiği tahmini doğum tarihi'));
    await tester.pump();
    await tapSubmit(tester);
    expect(calls.single.lmpDate, isNull);
    expect(calls.single.doctorDueDate, day(200));
  });

  testWidgets('yalnızca TDT verilmişse TDT modunda açılır', (tester) async {
    final calls = <OnboardingInput>[];
    await tester.pumpWidget(
      host(
        OnboardingView(
          today: today,
          initialDisplayName: 'Ayşe',
          initialDoctorDueDate: day(-29),
          onSubmit: (i) async => calls.add(i),
        ),
      ),
    );
    await tapSubmit(tester);
    expect(find.text('Bu tarih çok eski, kontrol et.'), findsOneWidget);
    expect(calls, isEmpty);
  });

  testWidgets('42 haftadan eski SAT uyarı verir ama engellemez', (
    tester,
  ) async {
    final calls = <OnboardingInput>[];
    await tester.pumpWidget(
      host(
        OnboardingView(
          today: today,
          initialDisplayName: 'Ayşe',
          initialLmpDate: day(-301),
          onSubmit: (i) async => calls.add(i),
        ),
      ),
    );
    expect(
      find.text('Bu tarih 42 haftadan eski. Lütfen kontrol et.'),
      findsOneWidget,
    );
    await tapSubmit(tester);
    expect(calls, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('eski başlangıç tarihi seçiciyi çökertmez', (tester) async {
    await tester.pumpWidget(
      host(
        OnboardingView(
          today: today,
          initialLmpDate: day(-400),
          onSubmit: (_) async {},
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('isSubmitting iken buton devre dışı', (tester) async {
    await tester.pumpWidget(
      host(
        OnboardingView(
          today: today,
          isSubmitting: true,
          onSubmit: (_) async {},
        ),
      ),
    );
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('errorMessage formun üstünde görünür', (tester) async {
    await tester.pumpWidget(
      host(
        OnboardingView(
          today: today,
          errorMessage: 'Bu kayıt zaten var.',
          onSubmit: (_) async {},
        ),
      ),
    );
    final error = tester.getTopLeft(find.text('Bu kayıt zaten var.'));
    final name = tester.getTopLeft(find.bySemanticsLabel('Adın'));
    expect(error.dy, lessThan(name.dy));
  });

  testWidgets('ad alanı gizliyse başlangıç adı gönderilir', (tester) async {
    final calls = <OnboardingInput>[];
    await tester.pumpWidget(
      host(
        OnboardingView(
          today: today,
          showNameField: false,
          submitLabel: 'Kaydet',
          initialDisplayName: 'Ayşe',
          initialLmpDate: day(-60),
          onSubmit: (i) async => calls.add(i),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Adın'), findsNothing);
    expect(find.text('Hoş geldin, birlikte başlayalım'), findsNothing);
    await tapSubmit(tester, 'Kaydet');
    expect(calls.single.displayName, 'Ayşe');
  });

  testWidgets('tahmin uyarısı görünür', (tester) async {
    await tester.pumpWidget(
      host(OnboardingView(today: today, onSubmit: (_) async {})),
    );
    expect(
      find.text(
        'Tahmini hesaplamadır, doktorunun değerlendirmesinin yerine geçmez.',
      ),
      findsOneWidget,
    );
  });

  test('görünüm Riverpod ve Supabase import etmez', () {
    final source = File(
      'lib/features/pregnancy/presentation/onboarding_view.dart',
    ).readAsStringSync();
    expect(source, isNot(contains('flutter_riverpod')));
    expect(source, isNot(contains('supabase_flutter')));
  });
}

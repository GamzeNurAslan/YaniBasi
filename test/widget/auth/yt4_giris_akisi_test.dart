import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/dates/calendar_date.dart';
import 'package:yanibasi_app/core/widgets/brand_mark.dart';
import 'package:yanibasi_app/core/widgets/step_progress.dart';
import 'package:yanibasi_app/features/auth/presentation/sign_in_view.dart';
import 'package:yanibasi_app/features/auth/presentation/sign_up_view.dart';
import 'package:yanibasi_app/features/consent/domain/consent_texts.dart';
import 'package:yanibasi_app/features/consent/presentation/consent_view.dart';
import 'package:yanibasi_app/features/pregnancy/presentation/onboarding_view.dart';

const _tagline = 'Haftaların, ölçümlerin ve randevuların tek yerde.';

Widget host(
  Widget view, {
  Size size = const Size(360, 800),
  double scale = 1.0,
  double keyboard = 0,
}) {
  return MaterialApp(
    theme: buildAppTheme(),
    locale: const Locale('tr', 'TR'),
    supportedLocales: const [Locale('tr', 'TR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(scale),
        viewInsets: EdgeInsets.only(bottom: keyboard),
      ),
      child: Scaffold(body: view),
    ),
  );
}

SignInView signIn() => SignInView(
  onSubmit: (_, _) async {},
  onGoToSignUp: () {},
  onForgotPassword: () {},
);

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  group('giriş', () {
    testWidgets('uzun ekranda marka paneli ve slogan görünür', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host(signIn()));
      expect(find.text(_tagline), findsOneWidget);
      expect(find.text('Hoş geldin'), findsOneWidget);
      expect(find.byType(BrandMark), findsWidgets);
    });

    testWidgets('klavye açılınca panel gizlenir, form kalır', (tester) async {
      await tester.pumpWidget(host(signIn(), keyboard: 300));
      expect(find.text(_tagline), findsNothing);
      expect(find.text('Giriş yap'), findsOneWidget);
    });

    testWidgets('kısa ekranda 1.3 ölçekte taşma yok', (tester) async {
      await tester.pumpWidget(
        host(signIn(), size: const Size(360, 640), scale: 1.3),
      );
      expect(find.text(_tagline), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('öğrenci notu ve Şifremi unuttum görünür', (tester) async {
      await tester.pumpWidget(host(signIn()));
      expect(find.text('Şifremi unuttum'), findsOneWidget);
      await tester.ensureVisible(find.text('Hesabın yok mu? Kayıt ol'));
      expect(
        find.text(
          'Bu bir öğrenci projesidir. Gerçek sağlık bilgilerini girme.',
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('kayıt: adım çubuğu ilk adımda, Kayıt ol alt çubukta', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(SignUpView(onSubmit: (_, _, _) async {}, onGoToSignIn: () {})),
    );
    final steps = tester.widget<StepProgress>(find.byType(StepProgress));
    expect(steps.current, 0);
    expect(steps.labels, ['Hesap', 'Rıza', 'Gebelik']);
    expect(find.text('Kayıt ol'), findsOneWidget);
  });

  group('rıza', () {
    ConsentView consent() => ConsentView(onAccept: () {}, onSignOut: () {});

    testWidgets('dört soru görünür, tam metin açılır panelde', (tester) async {
      await tester.pumpWidget(host(consent()));
      for (final item in consentSummary) {
        expect(find.text(item.question), findsOneWidget);
        expect(find.text(item.answer), findsOneWidget);
      }
      expect(find.text(consentBody), findsNothing);

      await tester.ensureVisible(find.text('Tam metni oku'));
      await tester.tap(find.text('Tam metni oku'));
      await tester.pumpAndSettle();
      expect(find.text(consentBody), findsOneWidget);
    });

    testWidgets('işaretlenmeden Onayla pasif, işaretlenince etkin', (
      tester,
    ) async {
      var accepted = 0;
      await tester.pumpWidget(
        host(ConsentView(onAccept: () => accepted++, onSignOut: () {})),
      );
      FilledButton button() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Onayla'),
      );
      expect(button().onPressed, isNull);

      await tester.ensureVisible(find.byType(CheckboxListTile));
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();
      expect(button().onPressed, isNotNull);
      await tester.tap(find.widgetWithText(FilledButton, 'Onayla'));
      expect(accepted, 1);
    });

    testWidgets('1.3 ölçekte taşma yok', (tester) async {
      await tester.pumpWidget(
        host(consent(), size: const Size(360, 640), scale: 1.3),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('başlangıç', () {
    final today = DateTime(2026, 10, 26);

    testWidgets('adım çubuğu son adımda; tarih seçilince sonuç kartı', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          OnboardingView(
            today: today,
            initialDisplayName: 'Ayşe',
            initialLmpDate: CalendarDate.addDays(today, -168),
            onSubmit: (_) async {},
          ),
        ),
      );
      expect(tester.widget<StepProgress>(find.byType(StepProgress)).current, 2);
      expect(find.text('BU TARİHE GÖRE'), findsOneWidget);
      expect(find.text('24'), findsWidgets); // sonuç kartı ve takvim günü
      expect(find.text('hafta 0 gün'), findsOneWidget);
    });

    testWidgets('tarih seçilmeden sonuç kartı yok', (tester) async {
      await tester.pumpWidget(
        host(
          OnboardingView(
            today: today,
            initialDisplayName: 'Ayşe',
            onSubmit: (_) async {},
          ),
        ),
      );
      expect(find.text('BU TARİHE GÖRE'), findsNothing);
    });

    testWidgets('gebelik düzenleme modunda adım çubuğu yok', (tester) async {
      await tester.pumpWidget(
        host(
          OnboardingView(
            today: today,
            showNameField: false,
            initialLmpDate: CalendarDate.addDays(today, -30),
            submitLabel: 'Kaydet',
            onSubmit: (_) async {},
          ),
        ),
      );
      expect(find.byType(StepProgress), findsNothing);
      expect(find.text('Kaydet'), findsOneWidget);
    });
  });
}

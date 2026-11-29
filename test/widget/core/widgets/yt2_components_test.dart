import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/app_button.dart';
import 'package:yanibasi_app/core/widgets/app_card.dart';
import 'package:yanibasi_app/core/widgets/app_segmented.dart';
import 'package:yanibasi_app/core/widgets/app_text_field.dart';
import 'package:yanibasi_app/core/widgets/bottom_action_bar.dart';
import 'package:yanibasi_app/core/widgets/disclaimer_text.dart';
import 'package:yanibasi_app/core/widgets/empty_state.dart';
import 'package:yanibasi_app/core/widgets/error_state.dart';
import 'package:yanibasi_app/core/widgets/eyebrow.dart';
import 'package:yanibasi_app/core/widgets/icon_badge.dart';
import 'package:yanibasi_app/core/widgets/info_banner.dart';
import 'package:yanibasi_app/showcase/bilesen_ornekleri.dart';

Widget host(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

Color? cardColor(WidgetTester tester) =>
    tester.widget<Card>(find.byType(Card)).color;

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  group('AppCard', () {
    final tones = {
      AppCardTone.plain: AppColors.white,
      AppCardTone.peach: AppColors.peach,
      AppCardTone.sky: AppColors.aqua,
      AppCardTone.honey: AppColors.butter,
      AppCardTone.mint: AppColors.seafoam,
      AppCardTone.sand: AppColors.paper,
      AppCardTone.dark: AppColors.deep,
    };
    for (final e in tones.entries) {
      testWidgets('ton ${e.key.name} doğru zemin', (tester) async {
        await tester.pumpWidget(
          host(AppCard(tone: e.key, child: const Text('x'))),
        );
        expect(cardColor(tester), e.value);
      });
    }

    testWidgets('eski color parametresi tonu ezer', (tester) async {
      await tester.pumpWidget(
        host(
          const AppCard(
            tone: AppCardTone.dark,
            color: AppColors.butter,
            child: Text('x'),
          ),
        ),
      );
      expect(cardColor(tester), AppColors.butter);
    });

    testWidgets('koyu kartta metin beyaz', (tester) async {
      await tester.pumpWidget(
        host(const AppCard(tone: AppCardTone.dark, child: Text('x'))),
      );
      final style = DefaultTextStyle.of(tester.element(find.text('x')));
      expect(style.style.color, AppColors.white);
    });
  });

  group('AppButton', () {
    testWidgets('ikonlu buton ikon ve metni gösterir', (tester) async {
      await tester.pumpWidget(
        host(AppButton(label: 'Ekle', icon: Icons.add, onPressed: () {})),
      );
      expect(find.text('Ekle'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('her çeşit çizilir ve basılabilir', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          Column(
            children: [
              for (final v in AppButtonVariant.values)
                AppButton(
                  label: v.name,
                  variant: v,
                  size: AppButtonSize.small,
                  onPressed: () => taps++,
                ),
            ],
          ),
        ),
      );
      for (final v in AppButtonVariant.values) {
        await tester.tap(find.text(v.name));
      }
      expect(taps, AppButtonVariant.values.length);
    });
  });

  group('InfoBanner', () {
    final tones = {
      InfoBannerTone.info: AppColors.aqua,
      InfoBannerTone.warning: AppColors.peach,
      InfoBannerTone.note: AppColors.butter,
      InfoBannerTone.outline: Colors.transparent,
    };
    for (final e in tones.entries) {
      testWidgets('ton ${e.key.name}', (tester) async {
        await tester.pumpWidget(host(InfoBanner(text: 'not', tone: e.key)));
        final box = tester.widget<Container>(find.byType(Container).first);
        expect((box.decoration! as BoxDecoration).color, e.value);
        expect(find.text('not'), findsOneWidget);
      });
    }
  });

  testWidgets('IconBadge: boyut ve ton', (tester) async {
    await tester.pumpWidget(
      host(
        const Column(
          children: [
            IconBadge(icon: Icons.add, key: Key('small')),
            IconBadge(icon: Icons.add, large: true, key: Key('large')),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('small'))), const Size(40, 40));
    expect(tester.getSize(find.byKey(const Key('large'))), const Size(48, 48));
  });

  testWidgets('Eyebrow büyük harfle çizer, ekran okuyucu özgün metni okur', (
    tester,
  ) async {
    await tester.pumpWidget(host(const Eyebrow('pazar, 29 kasım')));
    expect(find.text('PAZAR, 29 KASIM'), findsOneWidget);
    expect(find.bySemanticsLabel('pazar, 29 kasım'), findsOneWidget);
  });

  testWidgets('DisclaimerText metni ve ikonu gösterir', (tester) async {
    await tester.pumpWidget(host(const DisclaimerText('Not metni')));
    expect(find.text('Not metni'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
  });

  testWidgets('BottomActionBar çocuğu gösterir', (tester) async {
    await tester.pumpWidget(host(const BottomActionBar(child: Text('Kaydet'))));
    expect(find.text('Kaydet'), findsOneWidget);
  });

  testWidgets('AppSegmented: seçim ve geri çağrı', (tester) async {
    var selected = 'a';
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => host(
          AppSegmented<String>(
            segments: const [
              AppSegment(value: 'a', label: 'Ölçümler'),
              AppSegment(value: 'b', label: 'Belirtiler', count: '9/14'),
            ],
            selected: selected,
            onChanged: (v) => setState(() => selected = v),
          ),
        ),
      ),
    );
    expect(find.text('Belirtiler 9/14'), findsOneWidget);
    await tester.tap(find.text('Belirtiler 9/14'));
    await tester.pump();
    expect(selected, 'b');
  });

  testWidgets('AppTextField: etiket üstte, alan etiketle bulunur', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const AppTextField(label: 'E-posta', hint: 'ornek@ornek.com')),
    );
    expect(find.text('E-posta'), findsOneWidget);
    final label = tester.getTopLeft(find.text('E-posta')).dy;
    final field = tester.getTopLeft(find.byType(TextFormField)).dy;
    expect(label, lessThan(field));
  });

  testWidgets('EmptyState: başlık ve eylem', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      host(
        EmptyState(
          title: 'Henüz yok',
          message: 'Ekle',
          actionLabel: 'Başla',
          onAction: () => pressed = true,
        ),
      ),
    );
    expect(find.text('Henüz yok'), findsOneWidget);
    await tester.tap(find.text('Başla'));
    expect(pressed, isTrue);
  });

  testWidgets('ErrorState: mesaj ve "Tekrar dene"', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      host(ErrorState(message: 'Yüklenemedi', onRetry: () => retried = true)),
    );
    expect(find.text('Yüklenemedi'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
    await tester.tap(find.text('Tekrar dene'));
    expect(retried, isTrue);
  });

  testWidgets('bileşen örnekleri sayfası hatasız çizilir', (tester) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: BilesenOrnekleri()),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('BİLEŞENLER'), findsNothing);
    expect(find.text('TEMEL BİLEŞENLER'), findsOneWidget);
  });

  testWidgets('bileşenler 360×640 ve 1.3 ölçekte taşmaz', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.3),
        ),
        child: host(
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                AppCard(
                  tone: AppCardTone.peach,
                  child: const Text('Uzun bir kart metni burada görünür'),
                ),
                const InfoBanner(text: 'Uzun bir bilgi notu metni burada.'),
                AppButton(label: 'Kaydet', icon: Icons.add, onPressed: () {}),
                AppSegmented<int>(
                  segments: const [
                    AppSegment(value: 1, label: 'Ölçümler'),
                    AppSegment(value: 2, label: 'Belirtiler'),
                  ],
                  selected: 1,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}

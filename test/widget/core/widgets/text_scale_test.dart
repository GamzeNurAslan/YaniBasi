import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/app_button.dart';
import 'package:yanibasi_app/core/widgets/app_card.dart';
import 'package:yanibasi_app/core/widgets/app_text_field.dart';
import 'package:yanibasi_app/core/widgets/async_value_view.dart';
import 'package:yanibasi_app/core/widgets/empty_state.dart';
import 'package:yanibasi_app/core/widgets/error_state.dart';
import 'package:yanibasi_app/core/widgets/info_banner.dart';
import 'package:yanibasi_app/core/widgets/section_header.dart';

const _uzun =
    'Bu oldukça uzun bir metin; dar ekranda ve büyük yazı ölçeğinde '
    'satırlara bölünmeli, taşmamalı.';

/// Dar bir telefon (360 dp) ve 1,3 yazı ölçeği altında çizer.
Future<void> pumpScaled(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: app!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  final cases = <String, Widget>{
    'AppButton': AppButton(label: _uzun, onPressed: () {}),
    'AppTextField': const AppTextField(label: _uzun, hint: _uzun),
    'AppCard': const AppCard(child: Text(_uzun)),
    'EmptyState': EmptyState(
      message: _uzun,
      actionLabel: 'Randevu ekle',
      onAction: () {},
    ),
    'ErrorState': ErrorState(message: _uzun, onRetry: () {}),
    'SectionHeader': SectionHeader(
      title: _uzun,
      actionLabel: 'Tümünü gör',
      onAction: () {},
    ),
    'InfoBanner': const InfoBanner(text: _uzun, tone: InfoBannerTone.warning),
    'AsyncValueView': AsyncValueView<String>(
      value: const AsyncData<String>(_uzun),
      data: (text) => Text(text),
    ),
  };

  for (final entry in cases.entries) {
    testWidgets('${entry.key}: 1,3 yazı ölçeğinde taşma yok', (tester) async {
      await pumpScaled(tester, entry.value);
      expect(tester.takeException(), isNull);
    });
  }
}

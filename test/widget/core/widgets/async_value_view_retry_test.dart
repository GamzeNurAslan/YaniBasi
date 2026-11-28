// #130: Riverpod arka planda yeniden denerken hata beklemeden görünür;
// "Tekrar dene" sonuç gelene kadar gösterge gösterir.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/widgets/async_value_view.dart';

final _message = const NetworkFailure().userMessage;

/// Varsayılan Riverpod yeniden denemesi açık; [fail] ve [gate] ile yönetilir.
class Source {
  bool fail = true;
  Completer<void>? gate;
  int calls = 0;

  late final provider = FutureProvider.autoDispose<String>((ref) async {
    calls++;
    final g = gate;
    if (g != null) await g.future;
    if (fail) throw const NetworkFailure();
    return 'veri';
  });
}

Future<void> pumpSource(WidgetTester tester, Source source) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => AsyncValueView<String>(
              value: ref.watch(source.provider),
              onRetry: () => ref.invalidate(source.provider),
              data: Text.new,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('arka planda yeniden denenirken hata hemen görünür', (
    tester,
  ) async {
    final source = Source();
    await pumpSource(tester, source);

    expect(find.text(_message), findsOneWidget);
    expect(find.text('Tekrar dene'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // Otomatik denemeler sürerken mesaj kalır, göstergeye dönmez.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(_message), findsOneWidget, reason: '${i + 1}. saniye');
    }
    expect(source.calls, greaterThan(1));
  });

  testWidgets('ağ gelince dokunmadan veri görünür', (tester) async {
    final source = Source();
    await pumpSource(tester, source);
    source.fail = false;
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('veri'), findsOneWidget);
  });

  testWidgets('Tekrar dene: sonuç gelene kadar gösterge, yine hatada mesaj', (
    tester,
  ) async {
    final source = Source();
    await pumpSource(tester, source);
    final gate = source.gate = Completer<void>();

    await tester.tap(find.text('Tekrar dene'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(_message), findsNothing);

    gate.complete();
    source.gate = null;
    await tester.pump();
    await tester.pump();
    expect(find.text(_message), findsOneWidget);
  });

  testWidgets('Tekrar dene: otomatik denemeler bittikten sonra da çalışır', (
    tester,
  ) async {
    final source = Source();
    await pumpSource(tester, source);
    await tester.pump(const Duration(minutes: 2));
    expect(find.text(_message), findsOneWidget);

    final gate = source.gate = Completer<void>();
    source.fail = false;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    gate.complete();
    source.gate = null;
    await tester.pumpAndSettle();
    expect(find.text('veri'), findsOneWidget);
  });

  testWidgets('onRetry yoksa düğme yok', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AsyncValueView<String>(
            value: const AsyncError<String>(NetworkFailure(), StackTrace.empty),
            data: Text.new,
          ),
        ),
      ),
    );
    expect(find.text(_message), findsOneWidget);
    expect(find.text('Tekrar dene'), findsNothing);
  });
}

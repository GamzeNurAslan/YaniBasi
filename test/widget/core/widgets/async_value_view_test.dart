import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/async_value_view.dart';
import 'package:yanibasi_app/core/widgets/empty_state.dart';

Widget host(Widget w) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: w),
);

AsyncValueView<List<String>> view(
  AsyncValue<List<String>> value, {
  VoidCallback? onRetry,
  Widget? empty = const EmptyState(message: 'Liste boş.'),
}) {
  return AsyncValueView<List<String>>(
    value: value,
    isEmpty: (items) => items.isEmpty,
    empty: empty,
    onRetry: onRetry,
    data: (items) => Text(items.join(',')),
  );
}

void main() {
  testWidgets('yükleniyor: gösterge görünür', (tester) async {
    await tester.pumpWidget(host(view(const AsyncLoading<List<String>>())));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('veri: data çağrılır', (tester) async {
    await tester.pumpWidget(
      host(view(const AsyncData<List<String>>(['a', 'b']))),
    );
    expect(find.text('a,b'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('boş: verilen empty widget gösterilir', (tester) async {
    await tester.pumpWidget(host(view(const AsyncData<List<String>>([]))));
    expect(find.text('Liste boş.'), findsOneWidget);
  });

  testWidgets('boş: empty verilmezse varsayılan metin gösterilir', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(view(const AsyncData<List<String>>([]), empty: null)),
    );
    expect(find.text('Henüz kayıt yok.'), findsOneWidget);
  });

  testWidgets('hata: kullanıcı mesajı gösterilir, ham hata gösterilmez', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        view(
          AsyncError<List<String>>(
            Exception('select * from gizli_tablo'),
            StackTrace.empty,
          ),
        ),
      ),
    );
    expect(find.text('Bir şeyler ters gitti. Tekrar dene.'), findsOneWidget);
    expect(find.textContaining('gizli_tablo'), findsNothing);
  });

  testWidgets('hata: Tekrar dene onRetry çağırır', (tester) async {
    var n = 0;
    await tester.pumpWidget(
      host(
        view(
          AsyncError<List<String>>(Exception('x'), StackTrace.empty),
          onRetry: () => n++,
        ),
      ),
    );
    await tester.tap(find.text('Tekrar dene'));
    expect(n, 1);
  });

  testWidgets('yeniden yükleme: eski veri varsa veri görünmeye devam eder', (
    tester,
  ) async {
    var calls = 0;
    final second = Completer<List<String>>();
    final provider = FutureProvider<List<String>>((ref) {
      calls++;
      return calls == 1 ? Future.value(['eski']) : second.future;
    });
    late WidgetRef capturedRef;

    await tester.pumpWidget(
      ProviderScope(
        child: host(
          Consumer(
            builder: (context, ref, _) {
              capturedRef = ref;
              return view(ref.watch(provider));
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('eski'), findsOneWidget);

    capturedRef.invalidate(provider);
    await tester.pump();
    expect(find.text('eski'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    second.complete(['yeni']);
    await tester.pump();
    await tester.pump();
    expect(find.text('yeni'), findsOneWidget);
  });
}

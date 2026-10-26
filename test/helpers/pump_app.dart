import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:yanibasi_app/app/app.dart';
import 'package:yanibasi_app/app/router.dart';
import 'package:yanibasi_app/app/theme.dart';

import 'package:flutter_riverpod/misc.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    List<Override> overrides = const [],
  }) async {
    await initializeDateFormatting('tr_TR');

    await pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('tr', 'TR'),
          supportedLocales: const [Locale('tr', 'TR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: widget,
        ),
      ),
    );
  }

  Future<void> pumpRouterApp({
    String initialLocation = '/ana-sayfa',
    List<Override> overrides = const [],
  }) async {
    await initializeDateFormatting('tr_TR');

    await pumpWidget(
      ProviderScope(
        overrides: [
          ...overrides,
          initialLocationProvider.overrideWithValue(initialLocation),
        ],
        child: const YanibasiApp(),
      ),
    );
  }
}

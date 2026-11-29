import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/appointments/presentation/reminder_sync.dart';
import '../features/health_alert/presentation/heart_rate_alert_watcher.dart';
import '../features/tools/presentation/daily_reminders_providers.dart';
import 'router.dart';
import 'theme.dart';

class YanibasiApp extends ConsumerWidget {
  const YanibasiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Uygulama köküne bağlı: AppShell çıkışta dispose olur, cancelAll çalışmaz.
    ref.watch(reminderSyncProvider);
    // YT10: su ve vitamin hatırlatmaları oturum açılınca kurulur.
    ref.watch(dailyReminderSyncProvider);
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Yanıbaşı',
      // YT-S3: uygulama açıkken nabız uyarısı (seçenek A).
      builder: (context, child) => HeartRateAlertWatcher(
        onAlert: () => router.push('/uyari'),
        child: child ?? const SizedBox.shrink(),
      ),
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}

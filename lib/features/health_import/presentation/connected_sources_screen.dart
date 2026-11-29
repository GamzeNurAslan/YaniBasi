import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../health_alert/presentation/heart_rate_alert_providers.dart';
import '../data/health_connect_data_source.dart';
import 'connected_sources_providers.dart';
import 'connected_sources_view.dart';

/// `/profil/baglantilar` (YT12): Health Connect durumu ve izinleri.
class ConnectedSourcesScreen extends ConsumerWidget {
  const ConnectedSourcesScreen({super.key, this.onReadNow, this.onOpenAlert});

  /// "Şimdi oku" → aktarım ekranı (`/takip/aktar`).
  final VoidCallback? onReadNow;

  /// "Yakınına haber ver" ayarı (YT-S1).
  final VoidCallback? onOpenAlert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = ref.watch(healthConnectDataSourceProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bağlı kaynaklar')),
      body: AsyncValueView<HealthConnectStatus>(
        value: ref.watch(healthConnectStatusProvider),
        onRetry: () => ref.invalidate(healthConnectStatusProvider),
        data: (status) => ConnectedSourcesView(
          available: status.available,
          granted: status.granted,
          lastRead: ref.watch(healthLastReadProvider).value,
          now: ref.watch(clockProvider).now(),
          isFakeSource: source.isFake,
          alertEnabled: ref.watch(heartRateAlertRuleProvider).value?.enabled,
          onOpenAlert: onOpenAlert,
          onReadNow: () => onReadNow?.call(),
          // Health Connect izin ekranı (health paketinin izin isteği).
          onPermissions: () async {
            try {
              await source.ensurePermissions();
            } catch (_) {
              // İzin ekranı açılamazsa durum aynı kalır.
            }
            ref.invalidate(healthConnectStatusProvider);
          },
        ),
      ),
    );
  }
}

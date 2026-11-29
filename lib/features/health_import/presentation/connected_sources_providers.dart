import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../measurements/domain/measurement_type.dart';
import '../data/health_connect_data_source.dart';

/// "Son okuma" anı (YT12): yalnızca zaman, yerel depoda ve kullanıcıya özel.
/// Sağlık değeri saklanmaz.
String healthLastReadKey(String? userId) => userKey(userId, 'health_last_read');

final healthLastReadProvider = FutureProvider.autoDispose<DateTime?>((
  ref,
) async {
  final userId = ref.watch(currentUserIdProvider);
  final raw = await ref
      .read(localStoreProvider)
      .read(healthLastReadKey(userId));
  return raw == null ? null : DateTime.tryParse(raw)?.toLocal();
});

/// Health Connect durumu: kullanılabilir mi, hangi türlerin okuma izni var.
/// İzin istemez.
typedef HealthConnectStatus = ({bool available, Set<MeasurementType> granted});

final healthConnectStatusProvider =
    FutureProvider.autoDispose<HealthConnectStatus>((ref) async {
      ref.watch(currentUserIdProvider);
      final source = ref.watch(healthConnectDataSourceProvider);
      bool available;
      try {
        available = await source.isAvailable();
      } catch (_) {
        available = false;
      }
      if (!available) return (available: false, granted: <MeasurementType>{});
      return (available: true, granted: await source.grantedTypes());
    });

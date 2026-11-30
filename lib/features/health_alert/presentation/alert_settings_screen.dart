import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../profile/presentation/profile_controller.dart';
import '../../tools/presentation/tools_providers.dart';
import '../domain/heart_rate_alert.dart';
import 'alert_settings_view.dart';
import 'heart_rate_alert_providers.dart';

/// `/profil/baglantilar/uyari` (YT-S1).
class AlertSettingsScreen extends ConsumerWidget {
  const AlertSettingsScreen({super.key, this.onEditContact, this.onTrial});

  /// Acil durum kişisi (`/araclar/yakin`).
  final VoidCallback? onEditContact;

  /// Deneme uyarısı (`/uyari?deneme=1`; SMS açılmaz).
  final VoidCallback? onTrial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yakınına haber ver')),
      body: AsyncValueView<HeartRateAlertRule>(
        value: ref.watch(heartRateAlertRuleProvider),
        onRetry: () => ref.invalidate(heartRateAlertRuleProvider),
        data: (rule) => AlertSettingsView(
          rule: rule,
          contact: ref.watch(emergencyContactProvider).value,
          userName: ref.watch(profileControllerProvider).value?.displayName,
          lastTriggeredAt: ref.watch(alertLastTriggeredProvider).value,
          now: ref.watch(clockProvider).now(),
          onChanged: ref.read(heartRateAlertRuleProvider.notifier).save,
          onEditContact: () => onEditContact?.call(),
          onTrial: () => onTrial?.call(),
        ),
      ),
    );
  }
}

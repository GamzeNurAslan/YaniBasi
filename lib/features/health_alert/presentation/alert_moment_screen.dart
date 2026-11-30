import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../profile/presentation/profile_controller.dart';
import '../../tools/presentation/tools_providers.dart';
import '../domain/heart_rate_alert.dart';
import 'alert_moment_view.dart';
import 'heart_rate_alert_providers.dart';

/// SMS/arama uygulamasını açan fonksiyon; açılamazsa `false`.
typedef AlertLauncher = Future<bool> Function(Uri uri);

Future<bool> _launch(Uri uri) async {
  try {
    if (!await canLaunchUrl(uri)) return false;
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}

/// Testlerde sahte launcher verilir.
final alertLauncherProvider = Provider<AlertLauncher>((ref) => _launch);

/// SMS adresi: numara + mesaj (gövde `%20` ile kodlanır; bazı SMS
/// uygulamaları `+`'yı boşluğa çevirmez).
Uri alertSmsUri(String phone, String body) =>
    Uri.parse('sms:$phone?body=${Uri.encodeComponent(body)}');

/// `/uyari` (YT-S3): tam ekran uyarı anı. `?deneme=1` deneme kipidir.
class AlertMomentScreen extends ConsumerStatefulWidget {
  const AlertMomentScreen({super.key, this.trial = false, this.onClose});

  final bool trial;

  /// Kapanınca (router geri döner).
  final VoidCallback? onClose;

  static const smsFailed = 'Mesaj uygulaması açılamadı.';

  @override
  ConsumerState<AlertMomentScreen> createState() => _AlertMomentScreenState();
}

class _AlertMomentScreenState extends ConsumerState<AlertMomentScreen> {
  // Ekran açıkken izleyici kontrol yapmaz (YT-S4 bulgusu: deneme açıkken
  // gerçek uyarı tetiklenip soğumayı başlatıyor, üstüne ikinci ekran açıyordu).
  late final OpenAlertScreensController _open;
  bool _counted = false;

  @override
  void initState() {
    super.initState();
    _open = ref.read(openAlertScreensProvider.notifier);
    // Sağlayıcı ağaç kurulurken değiştirilmez: ilk kareden sonra.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _open.opened();
      _counted = true;
    });
  }

  @override
  void dispose() {
    if (_counted) {
      final open = _open;
      Future.microtask(open.closed);
    }
    super.dispose();
  }

  void _close() => widget.onClose?.call();

  Future<void> _sendSms() async {
    final contact = ref.read(emergencyContactProvider).value;
    final rule = ref.read(heartRateAlertRuleProvider).value;
    if (contact == null || rule?.minutes == null) {
      _close();
      return;
    }
    final messenger = ScaffoldMessenger.maybeOf(context);
    final launcher = ref.read(alertLauncherProvider);
    final body = alertMessage(
      minutes: rule!.minutes!,
      userName: ref.read(profileControllerProvider).value?.displayName,
    );
    final opened = await launcher(alertSmsUri(contact.dialNumber, body));
    if (!mounted) return;
    if (opened) {
      _close();
      return;
    }
    // SMS açılamazsa kişiyi aramayı öner (arama ekranı açılır).
    messenger?.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 10),
        content: const Text(AlertMomentScreen.smsFailed),
        action: SnackBarAction(
          label: 'Ara',
          onPressed: () => launcher(contact.telUri),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contact = ref.watch(emergencyContactProvider).value;
    final rule = ref.watch(heartRateAlertRuleProvider).value;
    return Scaffold(
      body: AlertMomentView(
        minutes: rule?.minutes ?? 0,
        contactName: contact?.name ?? 'yakının',
        trial: widget.trial,
        onCancel: _close,
        onSendNow: _sendSms,
        onExpire: _sendSms,
        onCall112: () =>
            ref.read(alertLauncherProvider)(Uri(scheme: 'tel', path: '112')),
      ),
    );
  }
}

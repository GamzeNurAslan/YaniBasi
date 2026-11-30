import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'heart_rate_alert_providers.dart';

/// Uygulama ön plandayken (seçenek A) kural etkinse 5 dakikada bir nabzı
/// değerlendirir; arka plana geçince zamanlayıcı durur. Uyarı bekleyen olunca
/// [onAlert] çağrılır (router `/uyari`'yı açar).
class HeartRateAlertWatcher extends ConsumerStatefulWidget {
  const HeartRateAlertWatcher({
    super.key,
    required this.child,
    required this.onAlert,
  });

  static const interval = Duration(minutes: 5);

  final Widget child;
  final VoidCallback onAlert;

  @override
  ConsumerState<HeartRateAlertWatcher> createState() =>
      _HeartRateAlertWatcherState();
}

class _HeartRateAlertWatcherState extends ConsumerState<HeartRateAlertWatcher>
    with WidgetsBindingObserver {
  Timer? _timer;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync(check: _foreground);
  }

  bool get _active =>
      ref.read(heartRateAlertRuleProvider).value?.isActive ?? false;

  /// Kural etkin ve uygulama açıkken zamanlayıcı çalışır; aksi halde durur.
  void _sync({bool check = false}) {
    if (_foreground && _active) {
      _timer ??= Timer.periodic(
        HeartRateAlertWatcher.interval,
        (_) => _check(),
      );
      // Kural değişikliği bildirilirken değil, bildirim bittikten sonra
      // (YT-S4 bulgusu: aksi halde kontrol eski kuralı okuyordu).
      if (check) scheduleMicrotask(_check);
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  Future<void> _check() async {
    try {
      await ref.read(heartRateAlertCheckerProvider).check();
    } catch (_) {
      // Okuma hatası uygulamayı durdurmaz.
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(heartRateAlertRuleProvider, (_, _) => _sync(check: true));
    ref.listen<bool>(pendingAlertProvider, (_, pending) {
      if (!pending) return;
      ref.read(pendingAlertProvider.notifier).clear();
      widget.onAlert();
    });
    return widget.child;
  }
}

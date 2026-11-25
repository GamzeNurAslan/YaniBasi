import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_failure.dart';
import '../core/supabase/supabase_providers.dart';
import '../core/widgets/error_state.dart';
import '../features/pregnancy/presentation/active_pregnancy_controller.dart';
import '../features/profile/presentation/profile_controller.dart';
import 'redirect.dart';
import 'router.dart';

/// Bu süre dolunca yükleme sürse de mesaj ve "Tekrar dene" görünür. Süresi
/// dolmuş oturumda ağ hatası ancak ~50 sn sonra geliyor (#178).
const splashSlowAfter = Duration(seconds: 20);

/// `/acilis`: oturum, profil ve gebelik yüklenirken bekletir. Yükleme bitince
/// router başka ekrana geçirir; arka plandaki otomatik denemeler sürer.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;
  bool _slow = false;

  // "Tekrar dene"den sonra yeni bir hata gelene kadar gösterge görünür.
  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(splashSlowAfter, () {
      if (mounted) {
        setState(() {
          _slow = true;
          _retrying = false;
        });
      }
    });
  }

  void _retry() {
    setState(() {
      _slow = false;
      _retrying = true;
    });
    _startTimer();
    if (ref.read(sessionStatusProvider) != SessionStatus.signedIn) {
      ref.invalidate(authStateProvider);
      return;
    }
    switch (ref.read(consentGateProvider)) {
      case ConsentGate.loading || ConsentGate.error:
        ref.invalidate(profileControllerProvider);
      case ConsentGate.given:
        ref.invalidate(activePregnancyProvider);
      case ConsentGate.missing:
        break;
    }
  }

  void _onChange(AsyncValue<Object?>? previous, AsyncValue<Object?> next) {
    final isNewError =
        next.hasError && !identical(next.stackTrace, previous?.stackTrace);
    if (_retrying && isNewError) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final error = _currentError();
    return Scaffold(
      body: !_retrying && (error != null || _slow)
          ? ErrorState(
              message: userMessageOf(error ?? const NetworkFailure()),
              onRetry: _retry,
            )
          : const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Yanıbaşı'),
                  SizedBox(height: 16),
                  CircularProgressIndicator(),
                ],
              ),
            ),
    );
  }

  /// Açılışı durduran hata. Gebelik yalnızca rıza tamamken izlenir: rızasız
  /// kullanıcı için gebelik sorgusu başlamamalı.
  Object? _currentError() {
    if (ref.watch(sessionStatusProvider) != SessionStatus.signedIn) return null;
    final consent = ref.watch(consentGateProvider);
    if (consent == ConsentGate.loading || consent == ConsentGate.error) {
      ref.listen(profileControllerProvider, _onChange);
      if (consent == ConsentGate.loading) return null;
      return ref.watch(profileControllerProvider).error;
    }
    if (consent == ConsentGate.given) {
      ref.listen(activePregnancyProvider, _onChange);
      if (ref.watch(pregnancyGateProvider) != PregnancyGate.error) return null;
      return ref.watch(activePregnancyProvider).error;
    }
    return null;
  }
}

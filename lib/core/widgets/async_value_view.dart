import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show AsyncData, AsyncError, AsyncValue;
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/widgets/empty_state.dart';
import 'package:yanibasi_app/core/widgets/error_state.dart';

/// Asenkron bir değerin dört durumunu tek yerde gösterir:
/// yükleniyor, hata (tekrar dene), boş ve veri.
///
/// Yeniden yüklemede (ör. `ref.invalidate`) eski veri varsa veri
/// göstermeye devam eder; ekran her yenilemede göstergeye dönmez.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.isEmpty,
    this.empty,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final bool Function(T data)? isEmpty;
  final Widget? empty;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncData(:final value) => _content(value),
      AsyncError(:final error) => ErrorState(
        message: userMessageOf(error),
        onRetry: onRetry,
      ),
      _ => _loading(),
    };
  }

  /// Yükleniyor. Yeniden yüklemede önceki veri varsa onu göstermeye devam eder.
  Widget _loading() {
    final previous = value.value;
    if (previous != null) {
      return _content(previous);
    }
    return const Center(child: _Loading());
  }

  Widget _content(T item) {
    final check = isEmpty;
    if (check != null && check(item)) {
      return empty ?? const EmptyState(message: 'Henüz kayıt yok.');
    }
    return data(item);
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Yükleniyor',
      child: const CircularProgressIndicator(),
    );
  }
}

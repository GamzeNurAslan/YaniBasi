import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show AsyncData, AsyncLoading, AsyncValue, AsyncValueExtensions;
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/widgets/empty_state.dart';
import 'package:yanibasi_app/core/widgets/error_state.dart';

/// Asenkron bir değerin dört durumunu tek yerde gösterir:
/// yükleniyor, hata (tekrar dene), boş ve veri.
///
/// Yeniden yüklemede (ör. `ref.invalidate`) eski veri varsa veri
/// göstermeye devam eder; ekran her yenilemede göstergeye dönmez.
///
/// Riverpod hatadan sonra arka planda yeniden dener; bu sırada değer
/// "yükleniyor" görünür ama hata zaten bellidir. Kullanıcı mesajı ve
/// "Tekrar dene"yi beklemeden görür (#130). "Tekrar dene"ye basınca yeni bir
/// sonuç gelene kadar gösterge görünür.
class AsyncValueView<T> extends StatefulWidget {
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
  State<AsyncValueView<T>> createState() => _AsyncValueViewState<T>();
}

class _AsyncValueViewState<T> extends State<AsyncValueView<T>> {
  // "Tekrar dene"ye basıldığı andaki hata. Aynı hata durdukça gösterge
  // görünür; yeni bir hata ya da veri gelince bırakılır.
  Object? _retriedError;
  StackTrace? _retriedStack;

  bool get _waitingForRetry {
    final value = widget.value;
    return _retriedError != null &&
        identical(value.error, _retriedError) &&
        identical(value.stackTrace, _retriedStack);
  }

  void _retry() {
    setState(() {
      _retriedError = widget.value.error;
      _retriedStack = widget.value.stackTrace;
    });
    widget.onRetry?.call();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    return switch (value) {
      AsyncData(:final value) => _content(value),
      // Yenilemede eski veri ekranda kalır.
      AsyncLoading() when value.hasValue => _content(value.requireValue),
      _ when value.hasError && !_waitingForRetry => ErrorState(
        message: userMessageOf(value.error!),
        onRetry: widget.onRetry == null ? null : _retry,
      ),
      _ => const Center(child: _Loading()),
    };
  }

  Widget _content(T item) {
    final check = widget.isEmpty;
    if (check != null && check(item)) {
      return widget.empty ?? const EmptyState(message: 'Henüz kayıt yok.');
    }
    return widget.data(item);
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

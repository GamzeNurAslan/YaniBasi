import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme.dart';

/// Uyarı anı (YT-S3, PNG 42): koyu tam ekran, 60 sn geri sayım (ten rengi
/// halka, kırmızı değil), en büyük düğme "İyiyim, iptal et". Süre dolunca
/// [onExpire] (SMS uygulaması mesaj yazılı açılır). Deneme kipinde süre
/// dolunca hiçbir şey açılmaz. Geri tuşu = iptal.
class AlertMomentView extends StatefulWidget {
  const AlertMomentView({
    super.key,
    required this.minutes,
    required this.contactName,
    required this.onCancel,
    required this.onSendNow,
    required this.onExpire,
    required this.onCall112,
    this.trial = false,
    this.seconds = 60,
  });

  final int minutes;
  final String contactName;
  final VoidCallback onCancel;
  final VoidCallback onSendNow;
  final VoidCallback onExpire;
  final VoidCallback onCall112;
  final bool trial;
  final int seconds;

  static const footer = 'Bu bir tıbbi uyarı değildir; saatin ölçümüne dayanır.';
  static const trialDone = 'Deneme bitti: gerçek uyarıda şimdi mesaj açılırdı.';

  @override
  State<AlertMomentView> createState() => _AlertMomentViewState();
}

class _AlertMomentViewState extends State<AlertMomentView> {
  late int _left = widget.seconds;
  Timer? _timer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (_done) return;
    setState(() => _left = (_left - 1).clamp(0, widget.seconds));
    if (_left == 0) {
      _finish();
      if (!widget.trial) widget.onExpire();
    }
  }

  void _finish() {
    _done = true;
    _timer?.cancel();
  }

  void _cancel() {
    _finish();
    widget.onCancel();
  }

  void _sendNow() {
    _finish();
    widget.onSendNow();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final m = _left ~/ 60;
    final s = (_left % 60).toString().padLeft(2, '0');
    final white = AppColors.white;
    final outline = OutlinedButton.styleFrom(
      foregroundColor: white,
      side: BorderSide(color: white.withValues(alpha: 0.4)),
      minimumSize: const Size(0, 56),
      backgroundColor: Colors.transparent,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _cancel();
        },
        child: Material(
          color: AppColors.deep,
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite_outline, size: 15, color: white),
                        const SizedBox(width: 4),
                        Text(
                          widget.trial ? 'Deneme' : 'Akıllı saat',
                          style: theme.labelMedium?.copyWith(color: white),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Nabzın ${widget.minutes} dakikadır belirlediğin sınırın '
                  'üstünde',
                  style: theme.headlineMedium?.copyWith(color: white),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.trial
                      ? 'Deneme: süre dolunca mesaj açılmaz.'
                      : 'İyiysen iptal et. Cevap vermezsen yakınına '
                            '(${widget.contactName}) mesaj hazırlanacak.',
                  style: theme.bodyMedium?.copyWith(
                    color: white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 32),
                Center(
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    label: 'Mesaja kalan $m dakika $s saniye',
                    excludeSemantics: true,
                    child: SizedBox(
                      width: 200,
                      height: 200,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: _left / widget.seconds,
                              strokeWidth: 8,
                              color: AppColors.peach,
                              backgroundColor: white.withValues(alpha: 0.12),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              MediaQuery.withClampedTextScaling(
                                maxScaleFactor: 1.15,
                                child: Text(
                                  '$m:$s',
                                  key: const Key('alert-countdown'),
                                  style: theme.displayMedium?.copyWith(
                                    color: white,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              Text(
                                'mesaja kalan',
                                style: theme.bodySmall?.copyWith(color: white),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_done && widget.trial) ...[
                  const SizedBox(height: 16),
                  Text(
                    AlertMomentView.trialDone,
                    textAlign: TextAlign.center,
                    style: theme.bodyMedium?.copyWith(color: white),
                  ),
                ],
                const SizedBox(height: 32),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: white,
                    foregroundColor: AppColors.deep,
                    minimumSize: const Size.fromHeight(60),
                  ),
                  onPressed: _cancel,
                  child: const Text('İyiyim, iptal et'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: outline,
                        onPressed: widget.trial ? null : _sendNow,
                        child: Text(
                          'Şimdi yaz: ${widget.contactName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      style: outline,
                      onPressed: widget.onCall112,
                      icon: const Icon(Icons.phone_outlined),
                      label: const Text('112'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  AlertMomentView.footer,
                  textAlign: TextAlign.center,
                  style: theme.bodySmall?.copyWith(
                    color: white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/info_banner.dart';
import '../../content/domain/disclaimers.dart';
import '../domain/weight_import_status.dart';
import '../domain/weight_sample.dart';

/// Kilo aktarımının saf görünümü; veri çekme ve yönlendirme içermez.
class WeightImportView extends StatefulWidget {
  const WeightImportView({
    super.key,
    required this.status,
    required this.candidates,
    required this.importedCount,
    required this.isBusy,
    required this.isFakeSource,
    required this.onScan,
    required this.onImport,
    required this.onClose,
    this.errorMessage,
  });

  final WeightImportStatus status;
  final List<WeightSample> candidates;
  final int importedCount;
  final bool isBusy;
  final bool isFakeSource;
  final VoidCallback onScan;
  final void Function(List<WeightSample> selected) onImport;
  final VoidCallback onClose;
  final String? errorMessage;

  @override
  State<WeightImportView> createState() => _WeightImportViewState();
}

class _WeightImportViewState extends State<WeightImportView> {
  // Seçim dışı bırakılanlar; varsayılan hepsi seçili.
  final _excluded = <WeightSample>{};

  List<WeightSample> get _selected => [
    for (final s in widget.candidates)
      if (!_excluded.contains(s)) s,
  ];

  @override
  Widget build(BuildContext context) {
    final error = widget.errorMessage;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (widget.isFakeSource) ...[
            const InfoBanner(
              text: 'Prototip: gösterilen kilolar uydurmadır.',
              tone: InfoBannerTone.warning,
            ),
            const SizedBox(height: 16),
          ],
          if (error != null) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
            const SizedBox(height: 16),
          ],
          ..._content(),
          const SizedBox(height: 24),
          const Text(Disclaimers.measurements),
        ],
      ),
    );
  }

  List<Widget> _content() {
    final scan = AppButton(
      label: 'Kiloları oku',
      onPressed: widget.onScan,
      isLoading: widget.isBusy,
    );
    switch (widget.status) {
      case WeightImportStatus.idle:
        return [
          const Text(
            'Son 30 gündeki kilo kayıtların telefonundan okunur. Sen seçip '
            'onaylamadan hiçbiri kaydedilmez.',
          ),
          const SizedBox(height: 16),
          scan,
        ];
      case WeightImportStatus.unavailable:
        return [
          const EmptyState(
            message: 'Health Connect bu telefonda kullanılamıyor.',
          ),
          scan,
        ];
      case WeightImportStatus.denied:
        return [
          const EmptyState(
            message:
                'Kilo okuma izni verilmedi. Kilonu elle eklemeye devam '
                'edebilirsin.',
          ),
          scan,
        ];
      case WeightImportStatus.done:
        return [
          EmptyState(message: '${widget.importedCount} kilo kaydı eklendi.'),
          AppButton(label: 'Takibe dön', onPressed: widget.onClose),
        ];
      case WeightImportStatus.ready:
        if (widget.candidates.isEmpty) {
          return [
            const EmptyState(message: 'Aktarılacak yeni kilo kaydı yok.'),
            AppButton(label: 'Takibe dön', onPressed: widget.onClose),
          ];
        }
        final selected = _selected;
        return [
          const Text('Eklemek istediklerini seç.'),
          for (final s in widget.candidates)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: !_excluded.contains(s),
              onChanged: widget.isBusy
                  ? null
                  : (value) => setState(() {
                      if (value ?? false) {
                        _excluded.remove(s);
                      } else {
                        _excluded.add(s);
                      }
                    }),
              title: Text(
                '${NumberFormat('0.##', 'tr_TR').format(s.weightKg)} kg',
              ),
              subtitle: Text(
                DateFormat('d MMM HH:mm', 'tr_TR').format(s.measuredAt),
              ),
            ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Seçilenleri ekle (${selected.length})',
            onPressed: selected.isEmpty
                ? null
                : () => widget.onImport(selected),
            isLoading: widget.isBusy,
          ),
        ];
    }
  }
}

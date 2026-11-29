import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/value_text.dart';
import '../../content/domain/disclaimers.dart';
import '../../measurements/domain/measurement_type.dart';
import '../../measurements/presentation/measurement_format.dart';
import '../domain/health_import.dart';
import '../domain/health_reading.dart';

/// Health Connect aktarımının saf görünümü (yeni tasarım v1.3, PNG 37);
/// veri çekme ve yönlendirme içermez.
class HealthImportView extends StatefulWidget {
  const HealthImportView({
    super.key,
    required this.status,
    required this.readings,
    required this.importedCount,
    required this.skippedCount,
    required this.isBusy,
    required this.isFakeSource,
    required this.onScan,
    required this.onImport,
    required this.onClose,
    required this.onOpenPrivacy,
    this.errorMessage,
  });

  final HealthImportStatus status;
  final List<HealthReading> readings;
  final int importedCount;
  final int skippedCount;
  final bool isBusy;
  final bool isFakeSource;
  final VoidCallback onScan;
  final void Function(
    List<HealthReading> selected,
    Map<String, GlucoseContext> glucoseContexts,
  )
  onImport;
  final VoidCallback onClose;
  final VoidCallback onOpenPrivacy;
  final String? errorMessage;

  static const intro =
      'Son 30 gündeki kilo, tansiyon, kan şekeri ve nabız kayıtların '
      'telefonundaki Health Connect\'ten okunur. Sen seçip onaylamadan hiçbiri '
      'kaydedilmez.';
  static const fakeNote = 'Prototip: gösterilen değerler uydurmadır.';
  static const listKey = Key('health-import-list');
  static const glucoseHint =
      'Seçtiğin kan şekeri kayıtları için ölçüm koşulunu seç.';

  @override
  State<HealthImportView> createState() => _HealthImportViewState();
}

class _HealthImportViewState extends State<HealthImportView> {
  // Seçim dışı bırakılanlar; varsayılan seçilebilen her kayıt seçili.
  final _excluded = <String>{};
  // Gizlenen türler (çipler); varsayılan hepsi görünür.
  final _hiddenTypes = <MeasurementType>{};
  final _glucoseContexts = <String, GlucoseContext>{};

  List<HealthReading> get _selected => [
    for (final r in widget.readings)
      if (r.selectable && !_excluded.contains(r.externalId)) r,
  ];

  bool get _missingGlucoseContext => _selected.any(
    (r) =>
        r.type == MeasurementType.bloodGlucose &&
        !_glucoseContexts.containsKey(r.externalId),
  );

  @override
  Widget build(BuildContext context) {
    final error = widget.errorMessage;
    final scroll = ListView(
      key: HealthImportView.listKey,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const _Direction(),
        const SizedBox(height: 16),
        const Text(HealthImportView.intro),
        if (widget.isFakeSource) ...[
          const SizedBox(height: 16),
          const InfoBanner(
            text: HealthImportView.fakeNote,
            tone: InfoBannerTone.warning,
          ),
        ],
        if (error != null) ...[
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
        const SizedBox(height: 20),
        ..._content(),
        const SizedBox(height: 24),
        const DisclaimerText(Disclaimers.measurements),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: 'Health Connect ve gizlilik',
            variant: AppButtonVariant.text,
            onPressed: widget.onOpenPrivacy,
          ),
        ),
      ],
    );
    return Column(
      children: [
        Expanded(child: scroll),
        BottomActionBar(child: _primaryAction()),
      ],
    );
  }

  Widget _primaryAction() {
    final scan = AppButton(
      label: 'Kayıtları oku',
      onPressed: widget.onScan,
      isLoading: widget.isBusy,
    );
    final back = AppButton(label: 'Takibe dön', onPressed: widget.onClose);
    switch (widget.status) {
      case HealthImportStatus.idle ||
          HealthImportStatus.unavailable ||
          HealthImportStatus.denied:
        return scan;
      case HealthImportStatus.done:
        return back;
      case HealthImportStatus.ready:
        if (!widget.readings.any((r) => r.selectable)) return back;
        final selected = _selected;
        return AppButton(
          label: 'Seçilenleri ekle (${selected.length})',
          onPressed: selected.isEmpty || _missingGlucoseContext
              ? null
              : () => widget.onImport(selected, {..._glucoseContexts}),
          isLoading: widget.isBusy,
        );
    }
  }

  List<Widget> _content() {
    switch (widget.status) {
      case HealthImportStatus.idle:
        return const [];
      case HealthImportStatus.unavailable:
        return const [
          EmptyState(
            icon: Icons.phonelink_erase_outlined,
            message: 'Health Connect bu telefonda kullanılamıyor.',
          ),
        ];
      case HealthImportStatus.denied:
        return const [
          EmptyState(
            icon: Icons.lock_outline,
            message:
                'Okuma izni verilmedi. Değerlerini elle eklemeye devam '
                'edebilirsin.',
          ),
        ];
      case HealthImportStatus.done:
        final skipped = widget.skippedCount;
        return [
          EmptyState(
            icon: Icons.check_circle_outline,
            message:
                '${widget.importedCount} kayıt eklendi.'
                '${skipped > 0 ? ' $skipped kayıt zaten vardı.' : ''}',
          ),
        ];
      case HealthImportStatus.ready:
        if (widget.readings.isEmpty) {
          return const [
            EmptyState(message: 'Aktarılacak yeni kayıt yok.'),
            DisclaimerText(pulseSeriesNote),
          ];
        }
        return _readyList();
    }
  }

  List<Widget> _readyList() {
    final counts = <MeasurementType, int>{};
    for (final r in widget.readings) {
      counts[r.type] = (counts[r.type] ?? 0) + 1;
    }
    final visible = [
      for (final r in widget.readings)
        if (!_hiddenTypes.contains(r.type)) r,
    ];
    return [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final type in MeasurementType.values)
              if (counts[type] case final count?)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('${type.label} ($count)'),
                    selected: !_hiddenTypes.contains(type),
                    onSelected: (on) => setState(
                      () => on
                          ? _hiddenTypes.remove(type)
                          : _hiddenTypes.add(type),
                    ),
                  ),
                ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: Text(
              'Eklemek istediklerini seç',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          TextButton(
            onPressed: widget.isBusy
                ? null
                : () => setState(() {
                    final allOn = _excluded.isEmpty;
                    _excluded.clear();
                    if (allOn) {
                      _excluded.addAll([
                        for (final r in widget.readings)
                          if (r.selectable) r.externalId,
                      ]);
                    }
                  }),
            child: Text(_excluded.isEmpty ? 'Hiçbirini seçme' : 'Tümünü seç'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      if (visible.isNotEmpty)
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0) const Divider(),
                _ReadingRow(
                  reading: visible[i],
                  selected: !_excluded.contains(visible[i].externalId),
                  enabled: !widget.isBusy,
                  glucoseContext: _glucoseContexts[visible[i].externalId],
                  onToggle: () => setState(() {
                    final id = visible[i].externalId;
                    _excluded.contains(id)
                        ? _excluded.remove(id)
                        : _excluded.add(id);
                  }),
                  onGlucoseContext: (c) => setState(
                    () => _glucoseContexts[visible[i].externalId] = c,
                  ),
                ),
              ],
            ],
          ),
        ),
      if (_missingGlucoseContext) ...[
        const SizedBox(height: 12),
        const DisclaimerText(HealthImportView.glucoseHint),
      ],
      const SizedBox(height: 12),
      const DisclaimerText(pulseSeriesNote),
    ];
  }
}

/// Health Connect → Yanıbaşı yön çizimi (PNG 37): veri telefondan uygulamaya
/// gelir, tersine gitmez.
class _Direction extends StatelessWidget {
  const _Direction();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    Widget end(IconBadgeTone tone, IconData icon, String label) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconBadge(icon: icon, tone: tone, large: true),
        const SizedBox(height: 6),
        Text(label, style: style),
      ],
    );
    return Semantics(
      container: true,
      label: "Health Connect'ten Yanıbaşı'na",
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          end(IconBadgeTone.sky, Icons.favorite_outline, 'Health Connect'),
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 0, 12, 20),
            child: Row(
              children: [
                Text('· · · · ·', style: TextStyle(color: AppColors.muted)),
                Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
          end(IconBadgeTone.peach, Icons.home_outlined, 'Yanıbaşı'),
        ],
      ),
    );
  }
}

class _ReadingRow extends StatelessWidget {
  const _ReadingRow({
    required this.reading,
    required this.selected,
    required this.enabled,
    required this.glucoseContext,
    required this.onToggle,
    required this.onGlucoseContext,
  });

  final HealthReading reading;
  final bool selected;
  final bool enabled;
  final GlucoseContext? glucoseContext;
  final VoidCallback onToggle;
  final ValueChanged<GlucoseContext> onGlucoseContext;

  static IconData _icon(MeasurementType type) => switch (type) {
    MeasurementType.weight => Icons.monitor_weight_outlined,
    MeasurementType.bloodPressure => Icons.speed_outlined,
    MeasurementType.pulse => Icons.favorite_outline,
    MeasurementType.bloodGlucose => Icons.water_drop_outlined,
  };

  (String, String) get _value => switch (reading.type) {
    MeasurementType.weight => (
      NumberFormat.decimalPattern('tr_TR').format(reading.weightKg),
      'kg',
    ),
    MeasurementType.bloodPressure => (
      '${reading.systolicMmhg}/${reading.diastolicMmhg}',
      'mmHg',
    ),
    MeasurementType.pulse => ('${reading.pulseBpm}', 'atım/dk'),
    MeasurementType.bloodGlucose => ('${reading.glucoseMgDl}', 'mg/dl'),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final can = reading.selectable && enabled;
    final checked = reading.selectable && selected;
    final reason = reading.alreadyImported
        ? 'Zaten eklendi'
        : reading.outOfRange
        ? 'Girilebilir aralığın dışında'
        : null;
    final title = reading.isRestingPulse
        ? '${reading.type.label} · dinlenme'
        : reading.type.label;
    final (value, unit) = _value;

    final row = InkWell(
      onTap: can ? onToggle : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 16, 12),
        child: Row(
          children: [
            Checkbox(value: checked, onChanged: can ? (_) => onToggle() : null),
            IconBadge(icon: _icon(reading.type)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  Text(
                    '${formatMeasuredAt(reading.measuredAt)} · '
                    '${sourceAppLabel(reading.sourceApp)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (reason != null)
                    Text(reason, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ValueText(value, unit: unit),
          ],
        ),
      ),
    );

    return Opacity(
      opacity: reading.selectable ? 1 : 0.55,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row,
          if (reading.type == MeasurementType.bloodGlucose && checked)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in GlucoseContext.values)
                    ChoiceChip(
                      label: Text(c.label),
                      selected: glucoseContext == c,
                      onSelected: enabled ? (_) => onGlucoseContext(c) : null,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

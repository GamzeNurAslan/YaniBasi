import 'package:flutter/material.dart';
import 'package:yanibasi_app/core/dates/calendar_date.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/app_button.dart';
import 'package:yanibasi_app/core/widgets/app_card.dart';
import 'package:yanibasi_app/core/widgets/bottom_action_bar.dart';
import 'package:yanibasi_app/core/widgets/info_banner.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';

enum _Preset { last30, sincePregnancy, custom }

class ReportOptionsView extends StatefulWidget {
  const ReportOptionsView({
    super.key,
    required this.today,
    required this.onPreview,
    this.pregnancyStart,
    this.birthPlanCount,
    this.birthPlanDefault = false,
  });

  final DateTime today;
  final DateTime? pregnancyStart;
  final ValueChanged<ReportOptions> onPreview;

  /// Doğum planında cevaplanan tercih sayısı (YT6.3). `null` iken anahtar
  /// yok; 0 iken pasif ve "Henüz tercih yok".
  final int? birthPlanCount;

  /// Doğum planı ekranındaki "Doktor raporuna ekle" (varsayılan).
  final bool birthPlanDefault;

  @override
  State<ReportOptionsView> createState() => _ReportOptionsViewState();
}

class _ReportOptionsViewState extends State<ReportOptionsView> {
  late DateTime _from;
  late DateTime _to;
  _Preset _preset = _Preset.last30;
  final Set<MeasurementType> _types = {...MeasurementType.values};
  bool _appointments = true;
  bool _questions = true;
  late bool _birthPlan =
      widget.birthPlanDefault && (widget.birthPlanCount ?? 0) > 0;

  DateTime get _today => CalendarDate.dateOnly(widget.today);

  // Doğum planı yerelden geç gelirse varsayılanı o an uygula.
  @override
  void didUpdateWidget(ReportOptionsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.birthPlanCount == null && widget.birthPlanCount != null) {
      _birthPlan = widget.birthPlanDefault && widget.birthPlanCount! > 0;
    }
  }

  @override
  void initState() {
    super.initState();
    _applyLast30();
  }

  void _applyLast30() {
    _from = CalendarDate.addDays(_today, -30);
    _to = _today;
  }

  String _fmt(DateTime d) => CalendarDate.format(d);

  Future<void> _pick({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('tr', 'TR'),
      initialDate: isFrom ? _from : _to,
      firstDate: CalendarDate.addDays(_today, -3650),
      lastDate: _today,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _preset = _Preset.custom;
      if (isFrom) {
        _from = CalendarDate.dateOnly(picked);
        if (_to.isBefore(_from)) _to = _from;
      } else {
        _to = CalendarDate.dateOnly(picked);
        if (_from.isAfter(_to)) _from = _to;
      }
    });
  }

  bool get _canPreview => _types.isNotEmpty || _appointments || _birthPlan;

  void _submit() {
    widget.onPreview(
      ReportOptions(
        from: _from,
        to: DateTime(_to.year, _to.month, _to.day, 23, 59, 59, 999),
        types: _types,
        includeAppointments: _appointments,
        includeQuestions: _appointments && _questions,
        includeBirthPlan: _birthPlan,
      ),
    );
  }

  /// "2 Kasım – 29 Kasım 2026" (yardım metni).
  String _rangeText() {
    // Ay adları sabit: yerel tarih verisi gerekmez (testlerde de çalışır).
    const months = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];
    String day(DateTime d, {required bool year}) =>
        '${d.day} ${months[d.month - 1]}${year ? ' ${d.year}' : ''}';
    return '${day(_from, year: _from.year != _to.year)} – '
        '${day(_to, year: true)}';
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.pregnancyStart;
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Rapor oluştur')),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                children: [
                  // PNG 24: sayfa başlığı ve açıklama.
                  Text('Doktoruna götür', style: theme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Seçtiğin kayıtlardan tek bir PDF hazırlanır.',
                    style: theme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  Text('Tarih aralığı', style: theme.titleLarge),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Son 30 gün'),
                        selected: _preset == _Preset.last30,
                        onSelected: (_) => setState(() {
                          _preset = _Preset.last30;
                          _applyLast30();
                        }),
                      ),
                      if (start != null)
                        ChoiceChip(
                          label: const Text('Gebelik başından beri'),
                          selected: _preset == _Preset.sincePregnancy,
                          onSelected: (_) => setState(() {
                            _preset = _Preset.sincePregnancy;
                            _from = CalendarDate.dateOnly(start);
                            _to = _today;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(_rangeText(), style: theme.bodySmall),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Başlangıç: ${_fmt(_from)}',
                          variant: AppButtonVariant.secondary,
                          size: AppButtonSize.small,
                          onPressed: () => _pick(isFrom: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppButton(
                          label: 'Bitiş: ${_fmt(_to)}',
                          variant: AppButtonVariant.secondary,
                          size: AppButtonSize.small,
                          onPressed: () => _pick(isFrom: false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Ölçümler', style: theme.titleLarge),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, type)
                            in MeasurementType.values.indexed) ...[
                          if (i > 0) const Divider(height: 1),
                          CheckboxListTile(
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(type.label),
                            value: _types.contains(type),
                            onChanged: (v) => setState(() {
                              if (v ?? false) {
                                _types.add(type);
                              } else {
                                _types.remove(type);
                              }
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Ek bölümler', style: theme.titleLarge),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Randevuları ekle'),
                          value: _appointments,
                          onChanged: (v) => setState(() => _appointments = v),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          title: const Text('Soruları ve notları ekle'),
                          value: _appointments && _questions,
                          onChanged: _appointments
                              ? (v) => setState(() => _questions = v)
                              : null,
                        ),
                        if (widget.birthPlanCount case final count?) ...[
                          const Divider(height: 1),
                          SwitchListTile(
                            title: const Text('Doğum planı'),
                            subtitle: Text(
                              count == 0 ? 'Henüz tercih yok' : '$count tercih',
                            ),
                            value: _birthPlan,
                            onChanged: count == 0
                                ? null
                                : (v) => setState(() => _birthPlan = v),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const InfoBanner(
                    tone: InfoBannerTone.outline,
                    icon: Icons.shield_outlined,
                    text:
                        'Rapor yalnızca bu telefonda oluşturulur. Paylaşıp '
                        'paylaşmamaya sen karar verirsin.',
                  ),
                ],
              ),
            ),
            BottomActionBar(
              child: AppButton(
                label: 'Önizle',
                icon: Icons.visibility_outlined,
                onPressed: _canPreview ? _submit : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:yanibasi_app/core/dates/calendar_date.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/app_button.dart';
import 'package:yanibasi_app/core/widgets/app_card.dart';
import 'package:yanibasi_app/core/widgets/icon_badge.dart';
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
  });

  final DateTime today;
  final DateTime? pregnancyStart;
  final ValueChanged<ReportOptions> onPreview;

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

  DateTime get _today => CalendarDate.dateOnly(widget.today);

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

  bool get _canPreview => _types.isNotEmpty || _appointments;

  void _submit() {
    widget.onPreview(
      ReportOptions(
        from: _from,
        to: DateTime(_to.year, _to.month, _to.day, 23, 59, 59, 999),
        types: _types,
        includeAppointments: _appointments,
        includeQuestions: _appointments && _questions,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.pregnancyStart;
    return Scaffold(
      appBar: AppBar(title: const Text('Rapor oluştur')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _Section(
              icon: Icons.date_range_outlined,
              title: 'Tarih aralığı',
              color: AppColors.butter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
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
                      Expanded(
                        child: AppButton(
                          label: 'Başlangıç: ${_fmt(_from)}',
                          variant: AppButtonVariant.secondary,
                          onPressed: () => _pick(isFrom: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppButton(
                          label: 'Bitiş: ${_fmt(_to)}',
                          variant: AppButtonVariant.secondary,
                          onPressed: () => _pick(isFrom: false),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              icon: Icons.monitor_heart_outlined,
              title: 'Ölçümler',
              color: AppColors.aqua,
              child: Column(
                children: [
                  for (final type in MeasurementType.values)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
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
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              icon: Icons.event_outlined,
              title: 'Randevular',
              color: AppColors.peach,
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Randevuları ekle'),
                    value: _appointments,
                    onChanged: (v) => setState(() => _appointments = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Soruları ve notları ekle'),
                    value: _appointments && _questions,
                    onChanged: _appointments
                        ? (v) => setState(() => _questions = v)
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const InfoBanner(
              text: 'Rapor yalnızca bu telefonda oluşturulur. Paylaşıp paylaşmamaya sen karar verirsin.',
            ),
            const SizedBox(height: 24),
            AppButton(label: 'Önizle', onPressed: _canPreview ? _submit : null),
          ],
        ),
      ),
    );
  }
}

/// Rapor ayarlarının renkli bölüm kartı: ikon rozeti, başlık ve içerik.
class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.color,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: color,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(icon: icon),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

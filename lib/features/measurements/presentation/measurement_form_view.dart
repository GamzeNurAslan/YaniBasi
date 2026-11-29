import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/dates/calendar_date.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../../../core/widgets/unsaved_changes_scope.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/big_value_field.dart';
import '../../content/domain/disclaimers.dart';
import '../domain/measurement_input.dart';
import '../domain/measurement_limits.dart';
import '../domain/measurement_type.dart';
import '../domain/measurement_validators.dart';

/// Ölçüm ekleme (`/takip/yeni`) ve düzenleme (`/takip/:id`) görünümü.
///
/// Düzenlemede (`initial != null`) ölçüm türü değiştirilemez.
class MeasurementFormView extends StatefulWidget {
  const MeasurementFormView({
    super.key,
    required this.now,
    required this.onSubmit,
    this.initial,
    this.initialType,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final DateTime now;
  final MeasurementInput? initial;

  /// Yeni kayıtta önceden seçili tür (listede seçili tür, YT7). Düzenlemede yok sayılır.
  final MeasurementType? initialType;
  final Future<void> Function(MeasurementInput input) onSubmit;
  final bool isSubmitting;
  final String? errorMessage;

  @override
  State<MeasurementFormView> createState() => _MeasurementFormViewState();
}

class _MeasurementFormViewState extends State<MeasurementFormView> {
  final _formKey = GlobalKey<FormState>();

  // Kullanıcı bir alanı değiştirdiyse geri tuşu onay ister (GC6.1).
  bool _changed = false;

  void _change(VoidCallback update) => setState(() {
    update();
    _changed = true;
  });
  late MeasurementType _type =
      widget.initial?.type ?? widget.initialType ?? MeasurementType.weight;
  late DateTime _measuredAt = widget.initial?.measuredAt ?? widget.now;
  late GlucoseContext? _context = widget.initial?.glucoseContext;
  bool _submitted = false;

  late final _weight = TextEditingController(
    text: _decimalText(widget.initial?.weightKg),
  );
  late final _systolic = TextEditingController(
    text: widget.initial?.systolicMmhg?.toString(),
  );
  late final _diastolic = TextEditingController(
    text: widget.initial?.diastolicMmhg?.toString(),
  );
  late final _pulse = TextEditingController(
    text: widget.initial?.pulseBpm?.toString(),
  );
  late final _glucose = TextEditingController(
    text: widget.initial?.glucoseMgDl?.toString(),
  );
  late final _note = TextEditingController(text: widget.initial?.note);

  static String? _decimalText(double? value) =>
      value?.toString().replaceAll('.', ',');

  @override
  void dispose() {
    _weight.dispose();
    _systolic.dispose();
    _diastolic.dispose();
    _pulse.dispose();
    _glucose.dispose();
    _note.dispose();
    super.dispose();
  }

  String? get _contextError =>
      _type == MeasurementType.bloodGlucose && _context == null
      ? 'Bir seçenek seç.'
      : null;

  String? get _measuredAtError => measuredAtError(_measuredAt, now: widget.now);

  Future<void> _pickDate() async {
    final today = CalendarDate.dateOnly(widget.now);
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('tr', 'TR'),
      initialDate: CalendarDate.dateOnly(_measuredAt),
      firstDate: CalendarDate.addDays(today, -730),
      lastDate: today,
    );
    if (picked == null || !mounted) return;
    _change(() {
      _measuredAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _measuredAt.hour,
        _measuredAt.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_measuredAt),
    );
    if (picked == null || !mounted) return;
    _change(() {
      _measuredAt = DateTime(
        _measuredAt.year,
        _measuredAt.month,
        _measuredAt.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _submit() {
    setState(() => _submitted = true);
    final fieldsValid = _formKey.currentState?.validate() ?? false;
    if (!fieldsValid || _contextError != null || _measuredAtError != null) {
      return;
    }
    final note = _note.text.trim();
    widget.onSubmit(
      MeasurementInput(
        type: _type,
        measuredAt: _measuredAt,
        note: note.isEmpty ? null : note,
        weightKg: _type == MeasurementType.weight
            ? parseDecimal(_weight.text)
            : null,
        systolicMmhg: _type == MeasurementType.bloodPressure
            ? parseInteger(_systolic.text)
            : null,
        diastolicMmhg: _type == MeasurementType.bloodPressure
            ? parseInteger(_diastolic.text)
            : null,
        pulseBpm:
            _type == MeasurementType.pulse ||
                _type == MeasurementType.bloodPressure
            ? parseInteger(_pulse.text)
            : null,
        glucoseMgDl: _type == MeasurementType.bloodGlucose
            ? parseInteger(_glucose.text)
            : null,
        glucoseContext: _type == MeasurementType.bloodGlucose ? _context : null,
      ),
    );
  }

  List<Widget> _typeFields() {
    const gap = SizedBox(height: 16);
    const number = TextInputType.number;
    const decimal = TextInputType.numberWithOptions(decimal: true);
    switch (_type) {
      case MeasurementType.weight:
        return [
          BigValueField(
            label: 'Kilo (kg)',
            controller: _weight,
            validator: (v) => weightError(v ?? ''),
            keyboardType: decimal,
          ),
        ];
      case MeasurementType.bloodPressure:
        return [
          // Büyük ve küçük tansiyon yan yana (PNG 14).
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BigValueField(
                  label: 'Büyük tansiyon (mmHg)',
                  controller: _systolic,
                  validator: (v) => systolicError(v ?? ''),
                  keyboardType: number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BigValueField(
                  label: 'Küçük tansiyon (mmHg)',
                  controller: _diastolic,
                  validator: (v) =>
                      diastolicError(v ?? '') ??
                      bloodPressurePairError(
                        parseInteger(_systolic.text),
                        parseInteger(v ?? ''),
                      ),
                  keyboardType: number,
                ),
              ),
            ],
          ),
          gap,
          AppTextField(
            label: 'Nabız (atım/dk) - isteğe bağlı',
            controller: _pulse,
            validator: (v) => optionalPulseError(v ?? ''),
            keyboardType: number,
          ),
        ];
      case MeasurementType.pulse:
        return [
          BigValueField(
            label: 'Nabız (atım/dk)',
            controller: _pulse,
            validator: (v) => pulseError(v ?? ''),
            keyboardType: number,
          ),
        ];
      case MeasurementType.bloodGlucose:
        final theme = Theme.of(context);
        final contextError = _submitted ? _contextError : null;
        return [
          BigValueField(
            label: 'Kan şekeri (mg/dl)',
            controller: _glucose,
            validator: (v) => glucoseError(v ?? ''),
            keyboardType: number,
          ),
          gap,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in GlucoseContext.values)
                ChoiceChip(
                  label: Text(option.label),
                  selected: _context == option,
                  onSelected: (_) => _change(() => _context = option),
                ),
            ],
          ),
          if (contextError != null) ...[
            const SizedBox(height: 8),
            Text(
              contextError,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locked = widget.initial != null;
    final dateError = _measuredAtError;

    final content = SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.errorMessage != null) ...[
              Semantics(
                liveRegion: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: theme.colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.errorMessage!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            // Tür seçimi dört kare kutu (PNG 14); düzenlemede kilitli.
            Row(
              children: [
                for (final (i, type) in MeasurementType.values.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _TypeTile(
                      type: type,
                      selected: _type == type,
                      onTap: locked || _type == type
                          ? null
                          : () => _change(() => _type = type),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              onChanged: () => _change(() {}),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ..._typeFields(),
                  const SizedBox(height: 8),
                  // Aralık bilgisi hata olmadan önce, yardım metni olarak.
                  Text(_rangeHelp(_type), style: theme.textTheme.bodySmall),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _PickerField(
                          label: 'Tarih',
                          value: DateFormat(
                            'd MMMM y',
                            'tr_TR',
                          ).format(_measuredAt),
                          icon: Icons.calendar_today_outlined,
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _PickerField(
                          label: 'Saat',
                          value: DateFormat('HH:mm').format(_measuredAt),
                          icon: Icons.schedule_outlined,
                          errorText: dateError,
                          onTap: _pickTime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Not',
                    controller: _note,
                    validator: noteError,
                    maxLength: MeasurementLimits.noteMaxLength,
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            DisclaimerText(Disclaimers.measurements),
          ],
        ),
      ),
    );
    // Kaydet alt çubukta; klavye açılınca üstüne çıkar (plan §5.5-7).
    return UnsavedChangesScope(
      hasChanges: _changed,
      child: Column(
        children: [
          Expanded(child: content),
          BottomActionBar(
            child: AppButton(
              label: 'Kaydet',
              onPressed: _submit,
              isLoading: widget.isSubmitting,
            ),
          ),
        ],
      ),
    );
  }

  /// Kabul edilen aralık (`measurement_limits.dart`).
  static String _rangeHelp(MeasurementType type) => switch (type) {
    MeasurementType.weight =>
      'Kabul edilen aralık: '
          '${MeasurementLimits.weightKgMin.round()}–'
          '${MeasurementLimits.weightKgMax.round()} kg.',
    MeasurementType.bloodPressure =>
      'Kabul edilen aralık: büyük ${MeasurementLimits.systolicMin}–'
          '${MeasurementLimits.systolicMax}, küçük '
          '${MeasurementLimits.diastolicMin}–'
          '${MeasurementLimits.diastolicMax} mmHg.',
    MeasurementType.pulse =>
      'Kabul edilen aralık: ${MeasurementLimits.pulseMin}–'
          '${MeasurementLimits.pulseMax} atım/dk.',
    MeasurementType.bloodGlucose =>
      'Kabul edilen aralık: ${MeasurementLimits.glucoseMin}–'
          '${MeasurementLimits.glucoseMax} mg/dl.',
  };
}

/// Tür seçim kutusu: ikon + ad; seçili `seafoam` zemin + `primary` kenarlık.
class _TypeTile extends StatelessWidget {
  const _TypeTile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final MeasurementType type;
  final bool selected;
  final VoidCallback? onTap;

  static IconData _icon(MeasurementType type) => switch (type) {
    MeasurementType.weight => Icons.monitor_weight_outlined,
    MeasurementType.bloodPressure => Icons.speed_outlined,
    MeasurementType.pulse => Icons.favorite_outline,
    MeasurementType.bloodGlucose => Icons.water_drop_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.seafoam : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.stone,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_icon(type), color: AppColors.deep, size: 22),
                  const SizedBox(height: 6),
                  Text(
                    type.label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.deep,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.errorText,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? errorText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          errorMaxLines: 3,
          suffixIcon: Icon(icon),
        ),
        child: Text(value),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/dates/calendar_date.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../../../core/widgets/severity_bars.dart';
import '../../../core/widgets/unsaved_changes_scope.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../content/domain/disclaimers.dart';
import '../domain/symptom_input.dart';
import '../domain/symptom_type.dart';
import '../domain/symptom_validators.dart';

/// Belirti ekleme (`/takip/belirti/yeni`) görünümü.
class SymptomFormView extends StatefulWidget {
  const SymptomFormView({
    super.key,
    required this.now,
    required this.onSubmit,
    this.initialLoggedAt,
    this.isSubmitting = false,
    this.errorMessage,
    this.onOpenDangerSigns,
  });

  /// Şiddet 4–5'teki uyarı kutusunun "Tehlike işaretlerine bak" bağlantısı.
  final VoidCallback? onOpenDangerSigns;

  final DateTime now;
  final DateTime? initialLoggedAt;
  final Future<void> Function(SymptomInput input) onSubmit;
  final bool isSubmitting;
  final String? errorMessage;

  @override
  State<SymptomFormView> createState() => _SymptomFormViewState();
}

class _SymptomFormViewState extends State<SymptomFormView> {
  final _formKey = GlobalKey<FormState>();

  // Kullanıcı bir alanı değiştirdiyse geri tuşu onay ister (GC6.1).
  bool _changed = false;

  void _change(VoidCallback update) => setState(() {
    update();
    _changed = true;
  });
  final _note = TextEditingController();
  late DateTime _loggedAt = widget.initialLoggedAt ?? widget.now;
  SymptomType? _symptom;
  int? _severity;
  bool _submitted = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String? get _symptomError =>
      _submitted && _symptom == null ? 'Bir belirti seç.' : null;

  String? get _severityError =>
      _submitted && _severity == null ? 'Şiddet seç.' : null;

  String? get _loggedAtError => loggedAtError(_loggedAt, now: widget.now);

  Future<void> _pickDate() async {
    final today = CalendarDate.dateOnly(widget.now);
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('tr', 'TR'),
      initialDate: CalendarDate.dateOnly(_loggedAt),
      firstDate: CalendarDate.addDays(today, -730),
      lastDate: today,
    );
    if (picked == null || !mounted) return;
    _change(() {
      _loggedAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _loggedAt.hour,
        _loggedAt.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_loggedAt),
    );
    if (picked == null || !mounted) return;
    _change(() {
      _loggedAt = DateTime(
        _loggedAt.year,
        _loggedAt.month,
        _loggedAt.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _submit() {
    setState(() => _submitted = true);
    final fieldsValid = _formKey.currentState?.validate() ?? false;
    final symptom = _symptom;
    final severity = _severity;
    if (!fieldsValid ||
        symptom == null ||
        severity == null ||
        _loggedAtError != null) {
      return;
    }
    final note = _note.text.trim();
    widget.onSubmit(
      SymptomInput(
        symptom: symptom,
        severity: severity,
        loggedAt: _loggedAt,
        note: note.isEmpty ? null : note,
      ),
    );
  }

  Widget _errorText(ThemeData theme, String text) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.error,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final symptomError = _symptomError;
    final severityError = _severityError;
    final severity = _severity;

    // Uyarı metni her durumda görünür (BY3.2 AC-2). Şiddet 4–5'te ten rengi
    // uyarı kutusunda ve tehlike işaretleri bağlantısıyla (YT7, PNG 16);
    // kayıt engellenmez.
    final strong = severity != null && severity >= 4;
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
            Text('Belirti', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in SymptomType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _symptom == type,
                    onSelected: (_) => _change(() => _symptom = type),
                  ),
              ],
            ),
            if (symptomError != null) _errorText(theme, symptomError),
            const SizedBox(height: 24),
            Text('Şiddet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            // Beş kare: her biri kendi basamağı + rakam; seçili mürekkep
            // dolgulu (PNG 16).
            Row(
              children: [
                for (
                  var value = SymptomLimits.severityMin;
                  value <= SymptomLimits.severityMax;
                  value++
                ) ...[
                  if (value > SymptomLimits.severityMin)
                    const SizedBox(width: 6),
                  Expanded(
                    child: ChoiceChip(
                      showCheckmark: false,
                      selectedColor: AppColors.deep,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: _severity == value
                              ? AppColors.deep
                              : AppColors.pebble,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      labelPadding: EdgeInsets.zero,
                      label: SizedBox(
                        width: double.infinity,
                        child: Column(
                          children: [
                            SeverityBars(
                              level: value,
                              onDark: _severity == value,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$value',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: _severity == value
                                    ? AppColors.white
                                    : AppColors.deep,
                              ),
                            ),
                          ],
                        ),
                      ),
                      selected: _severity == value,
                      onSelected: (_) => _change(() => _severity = value),
                    ),
                  ),
                ],
              ],
            ),
            if (severity != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  severityLabel(severity),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            if (severityError != null) _errorText(theme, severityError),
            if (strong) ...[
              const SizedBox(height: 16),
              AppCard(
                tone: AppCardTone.peach,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.warning_amber_outlined, size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text(Disclaimers.symptoms)),
                      ],
                    ),
                    if (widget.onOpenDangerSigns case final open?)
                      Padding(
                        padding: const EdgeInsets.only(left: 24),
                        child: TextButton.icon(
                          onPressed: open,
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.chevron_right, size: 18),
                          label: const Text('Tehlike işaretlerine bak'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              onChanged: () => _change(() {}),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _PickerField(
                          label: 'Tarih',
                          value: DateFormat(
                            'd MMMM y',
                            'tr_TR',
                          ).format(_loggedAt),
                          icon: Icons.calendar_today_outlined,
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _PickerField(
                          label: 'Saat',
                          value: DateFormat('HH:mm').format(_loggedAt),
                          icon: Icons.schedule_outlined,
                          errorText: _loggedAtError,
                          onTap: _pickTime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Not',
                    controller: _note,
                    validator: symptomNoteError,
                    maxLength: SymptomLimits.noteMaxLength,
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            if (!strong) ...[
              const SizedBox(height: 8),
              const DisclaimerText(Disclaimers.symptoms),
            ],
          ],
        ),
      ),
    );
    // Kaydet alt çubukta (plan §5.5-7).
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

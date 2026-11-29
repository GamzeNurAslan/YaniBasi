import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/unsaved_changes_scope.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/info_banner.dart';
import '../../auth/domain/auth_validators.dart';
import '../../content/domain/disclaimers.dart';
import '../domain/pregnancy_validators.dart';

class OnboardingInput {
  const OnboardingInput({
    required this.displayName,
    this.lmpDate,
    this.doctorDueDate,
  });

  final String displayName;
  final DateTime? lmpDate;
  final DateTime? doctorDueDate;
}

enum _DateMode { lmp, doctorDue }

/// Başlangıç formu (`/baslangic`) ve gebelik tarihlerini düzenleme
/// (`/profil/gebelik`, `showNameField: false`) görünümü.
class OnboardingView extends StatefulWidget {
  const OnboardingView({
    super.key,
    required this.today,
    required this.onSubmit,
    this.initialDisplayName,
    this.initialLmpDate,
    this.initialDoctorDueDate,
    this.isSubmitting = false,
    this.errorMessage,
    this.showNameField = true,
    this.submitLabel = 'Başla',
  });

  final DateTime today;
  final Future<void> Function(OnboardingInput input) onSubmit;
  final String? initialDisplayName;
  final DateTime? initialLmpDate;
  final DateTime? initialDoctorDueDate;
  final bool isSubmitting;
  final String? errorMessage;
  final bool showNameField;
  final String submitLabel;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final _formKey = GlobalKey<FormState>();

  // Kullanıcı bir alanı değiştirdiyse geri tuşu onay ister (GC6.1).
  bool _changed = false;

  void _change(VoidCallback update) => setState(() {
    update();
    _changed = true;
  });
  late final _name = TextEditingController(text: widget.initialDisplayName);
  late DateTime? _lmp = widget.initialLmpDate;
  late DateTime? _due = widget.initialDoctorDueDate;
  late _DateMode _mode =
      widget.initialLmpDate == null && widget.initialDoctorDueDate != null
      ? _DateMode.doctorDue
      : _DateMode.lmp;
  bool _submitted = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  DateTime? get _selectedLmp => _mode == _DateMode.lmp ? _lmp : null;
  DateTime? get _selectedDue => _mode == _DateMode.doctorDue ? _due : null;

  String? get _dateError {
    final fieldError = _mode == _DateMode.lmp
        ? lmpDateError(_lmp, today: widget.today)
        : doctorDueDateError(_due, today: widget.today);
    if (fieldError != null) return fieldError;
    if (!_submitted) return null;
    return pregnancyDatesFormError(
      lmpDate: _selectedLmp,
      doctorDueDate: _selectedDue,
    );
  }

  Future<void> _pickDate() async {
    final today = CalendarDate.dateOnly(widget.today);
    final isLmp = _mode == _DateMode.lmp;
    final first = CalendarDate.addDays(today, isLmp ? -300 : -28);
    final last = isLmp ? today : CalendarDate.addDays(today, 280);
    var initial = (isLmp ? _lmp : _due) ?? today;
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('tr', 'TR'),
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked == null || !mounted) return;
    _change(() {
      if (isLmp) {
        _lmp = CalendarDate.dateOnly(picked);
      } else {
        _due = CalendarDate.dateOnly(picked);
      }
    });
  }

  void _submit() {
    setState(() => _submitted = true);
    final nameValid = _formKey.currentState?.validate() ?? true;
    if (!nameValid || _dateError != null) return;
    widget.onSubmit(
      OnboardingInput(
        displayName: widget.showNameField
            ? _name.text.trim()
            : (widget.initialDisplayName ?? ''),
        lmpDate: _selectedLmp,
        doctorDueDate: _selectedDue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLmp = _mode == _DateMode.lmp;
    final date = isLmp ? _lmp : _due;
    final warning = isLmp ? lmpDateWarning(_lmp, today: widget.today) : null;
    final dateError = _dateError;

    final content = SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showNameField) ...[
              const SizedBox(height: 16),
              AppCard(
                color: theme.colorScheme.secondaryContainer,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const IconBadge(icon: Icons.favorite_border),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Hoş geldin, birlikte başlayalım',
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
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
            if (widget.showNameField) ...[
              Form(
                key: _formKey,
                onChanged: () => _change(() {}),
                child: AppTextField(
                  label: 'Adın',
                  controller: _name,
                  validator: displayNameError,
                  maxLength: 50,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.givenName],
                ),
              ),
              const SizedBox(height: 24),
            ],
            _ModeCard(
              label: 'Son adet tarihimi biliyorum',
              selected: isLmp,
              onTap: () => _change(() => _mode = _DateMode.lmp),
            ),
            const SizedBox(height: 12),
            _ModeCard(
              label: 'Doktorumun verdiği tahmini doğum tarihi',
              selected: !isLmp,
              onTap: () => _change(() => _mode = _DateMode.doctorDue),
            ),
            const SizedBox(height: 16),
            _DateField(
              label: isLmp ? 'Son adet tarihi' : 'Tahmini doğum tarihi',
              value: date == null
                  ? null
                  : DateFormat('d MMMM y', 'tr_TR').format(date),
              errorText: dateError,
              onTap: _pickDate,
            ),
            if (warning != null) ...[
              const SizedBox(height: 16),
              InfoBanner(text: warning, tone: InfoBannerTone.warning),
            ],
            const SizedBox(height: 24),
            AppButton(
              label: widget.submitLabel,
              onPressed: _submit,
              isLoading: widget.isSubmitting,
            ),
            const SizedBox(height: 16),
            InfoBanner(text: Disclaimers.estimate, icon: Icons.info_outline),
          ],
        ),
      ),
    );
    return UnsavedChangesScope(hasChanges: _changed, child: content);
  }
}

/// Tarih türü seçim kartı (radyo davranışı).
class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: Material(
        color: selected ? scheme.secondaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected ? scheme.primary : scheme.outline,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyLarge,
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

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.errorText,
    required this.onTap,
  });

  final String label;
  final String? value;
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
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        isEmpty: value == null,
        child: value == null ? null : Text(value!),
      ),
    );
  }
}

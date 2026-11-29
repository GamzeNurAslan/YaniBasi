import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../../../core/widgets/eyebrow.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/step_progress.dart';
import '../../../core/widgets/unsaved_changes_scope.dart';
import '../../auth/domain/auth_validators.dart';
import '../../auth/presentation/auth_form_layout.dart' show signUpStepLabels;
import '../../content/domain/disclaimers.dart';
import '../domain/gestational_age.dart';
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
    this.footer,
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

  /// Kaydırılan alanın en altında (uyarı metninden sonra) ek içerik; ör.
  /// gebelik bilgilerinde "Takibi sonlandır" bölümü (YT9, PNG 21).
  final Widget? footer;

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

  ({DateTime first, DateTime last, DateTime initial}) _range() {
    final today = CalendarDate.dateOnly(widget.today);
    final isLmp = _mode == _DateMode.lmp;
    final first = CalendarDate.addDays(today, isLmp ? -300 : -28);
    final last = isLmp ? today : CalendarDate.addDays(today, 280);
    var initial = CalendarDate.dateOnly((isLmp ? _lmp : _due) ?? today);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    return (first: first, last: last, initial: initial);
  }

  void _onDay(DateTime picked) => _change(() {
    final day = CalendarDate.dateOnly(picked);
    if (_mode == _DateMode.lmp) {
      _lmp = day;
    } else {
      _due = day;
    }
  });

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
    final range = _range();
    final result = date != null && dateError == null
        ? calculateGestationalAge(
            lmpDate: _selectedLmp,
            doctorDueDate: _selectedDue,
            today: CalendarDate.dateOnly(widget.today),
          )
        : null;

    final content = Column(
      children: [
        Expanded(
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.showNameField) ...[
                    const SizedBox(height: 4),
                    const StepProgress(current: 2, labels: signUpStepLabels),
                    const SizedBox(height: 24),
                    Text(
                      'Hoş geldin, birlikte başlayalım',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Haftanı ve tahmini doğum tarihini buradan hesaplarız.',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (widget.errorMessage != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: theme.colorScheme.error,
                          ),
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
                    hint: "SAT'ten hesaplanır",
                    selected: isLmp,
                    onTap: () => _change(() => _mode = _DateMode.lmp),
                  ),
                  const SizedBox(height: 12),
                  _ModeCard(
                    label: 'Doktorumun verdiği tahmini doğum tarihi',
                    hint: 'Doktor tarihi önceliklidir',
                    selected: !isLmp,
                    onTap: () => _change(() => _mode = _DateMode.doctorDue),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isLmp ? 'Son adet tarihi' : 'Tahmini doğum tarihi',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      if (date != null)
                        Text(
                          DateFormat('d MMMM y', 'tr_TR').format(date),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: CalendarDatePicker(
                      key: ValueKey(_mode),
                      initialDate: range.initial,
                      firstDate: range.first,
                      lastDate: range.last,
                      onDateChanged: _onDay,
                    ),
                  ),
                  if (dateError != null) ...[
                    const SizedBox(height: 8),
                    Semantics(
                      liveRegion: true,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 18,
                            color: theme.colorScheme.error,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              dateError,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (result != null) ...[
                    const SizedBox(height: 16),
                    AppCard(
                      tone: AppCardTone.mint,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Eyebrow('Bu tarihe göre'),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '${result.weeks}',
                                style: theme.textTheme.displaySmall,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'hafta ${result.days} gün',
                                  style: theme.textTheme.titleLarge,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tahmini doğum: '
                            '${DateFormat('d MMMM y', 'tr_TR').format(result.edd)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (warning != null) ...[
                    const SizedBox(height: 16),
                    InfoBanner(text: warning, tone: InfoBannerTone.warning),
                  ],
                  const SizedBox(height: 16),
                  const DisclaimerText(Disclaimers.estimate),
                  ?widget.footer,
                ],
              ),
            ),
          ),
        ),
        BottomActionBar(
          child: AppButton(
            label: widget.submitLabel,
            onPressed: _submit,
            isLoading: widget.isSubmitting,
          ),
        ),
      ],
    );
    return UnsavedChangesScope(hasChanges: _changed, child: content);
  }
}

/// Tarih türü seçim kartı (radyo davranışı). Seçili kart çam kenarlıklı.
class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.label,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.stone,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected ? AppColors.primary : AppColors.pebble,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(hint, style: theme.textTheme.bodySmall),
                      ],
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

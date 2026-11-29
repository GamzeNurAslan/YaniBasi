import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/unsaved_changes_scope.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/info_banner.dart';
import '../domain/appointment.dart';
import '../domain/appointment_validators.dart';
import '../domain/reminder_time.dart';
import 'appointment_format.dart';

/// Randevu ekleme ve düzenleme görünümü. `pregnancyId`, `onSubmit`'e giden
/// [AppointmentInput] için gerekir; view onu bilemez, screen verir.
class AppointmentFormView extends StatefulWidget {
  const AppointmentFormView({
    super.key,
    required this.now,
    required this.pregnancyId,
    required this.onSubmit,
    this.initial,
    this.isSubmitting = false,
    this.errorMessage,
    this.notificationsDenied = false,
  });

  final DateTime now;
  final String pregnancyId;
  final AppointmentInput? initial;
  final Future<void> Function(AppointmentInput input) onSubmit;
  final bool isSubmitting;
  final String? errorMessage;
  final bool notificationsDenied;

  @override
  State<AppointmentFormView> createState() => _AppointmentFormViewState();
}

class _AppointmentFormViewState extends State<AppointmentFormView> {
  final _formKey = GlobalKey<FormState>();

  // Kullanıcı bir alanı değiştirdiyse geri tuşu onay ister (GC6.1).
  bool _changed = false;

  void _change(VoidCallback update) => setState(() {
    update();
    _changed = true;
  });
  late DateTime _scheduledAt =
      widget.initial?.scheduledAt ??
      DateTime(
        widget.now.year,
        widget.now.month,
        widget.now.day,
        widget.now.hour + 1,
      );
  late int? _reminder =
      reminderOffsetOptions.contains(widget.initial?.reminderOffsetMinutes)
      ? widget.initial?.reminderOffsetMinutes
      : null;

  late final _title = TextEditingController(text: widget.initial?.title);
  late final _doctor = TextEditingController(text: widget.initial?.doctorName);
  late final _location = TextEditingController(text: widget.initial?.location);
  late final _notes = TextEditingController(text: widget.initial?.notes);

  @override
  void dispose() {
    _title.dispose();
    _doctor.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = CalendarDate.dateOnly(widget.now);
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('tr', 'TR'),
      initialDate: CalendarDate.dateOnly(_scheduledAt),
      firstDate: CalendarDate.addDays(today, -730),
      lastDate: CalendarDate.addDays(today, 730),
    );
    if (picked == null || !mounted) return;
    _change(() {
      _scheduledAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _scheduledAt.hour,
        _scheduledAt.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt),
    );
    if (picked == null || !mounted) return;
    _change(() {
      _scheduledAt = DateTime(
        _scheduledAt.year,
        _scheduledAt.month,
        _scheduledAt.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  String? _orNull(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmit(
      AppointmentInput(
        pregnancyId: widget.pregnancyId,
        title: _title.text.trim(),
        scheduledAt: _scheduledAt,
        doctorName: _orNull(_doctor),
        location: _orNull(_location),
        notes: _orNull(_notes),
        status: widget.initial?.status ?? AppointmentStatus.planned,
        reminderOffsetMinutes: _reminder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final warning = scheduledAtWarning(_scheduledAt, widget.now);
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
            Form(
              key: _formKey,
              onChanged: () => _change(() {}),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'Başlık',
                    controller: _title,
                    validator: titleError,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 8),
                  // Hazır başlıklar (PNG 19): dokununca alana yazar.
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in quickTitles)
                        ChoiceChip(
                          label: Text(t),
                          selected: _title.text.trim() == t,
                          onSelected: (_) => _change(() {
                            _title.text = t;
                            _title.selection = TextSelection.collapsed(
                              offset: t.length,
                            );
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _PickerField(
                          label: 'Tarih',
                          value: formatAppointmentDate(_scheduledAt),
                          icon: Icons.calendar_today_outlined,
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: _PickerField(
                          label: 'Saat',
                          value: formatAppointmentTime(_scheduledAt),
                          icon: Icons.schedule_outlined,
                          onTap: _pickTime,
                        ),
                      ),
                    ],
                  ),
                  if (warning != null) ...[
                    const SizedBox(height: 16),
                    InfoBanner(text: warning, tone: InfoBannerTone.warning),
                  ],
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Doktor adı',
                    controller: _doctor,
                    validator: doctorNameError,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.medical_services_outlined,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Yer',
                    controller: _location,
                    validator: locationError,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.place_outlined,
                  ),
                  const SizedBox(height: 16),
                  Text('Hatırlatma', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in reminderOffsetOptions)
                        ChoiceChip(
                          label: Text(reminderOffsetLabel(option)),
                          selected: _reminder == option,
                          onSelected: (_) => _change(() => _reminder = option),
                        ),
                    ],
                  ),
                  if (_reminder case final offset?) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.notifications_none_outlined,
                          size: 16,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Bildirim: ${reminderSentence(_scheduledAt, offset)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Hatırlatma yaklaşık zamanda gelir.',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (widget.notificationsDenied) ...[
                    const SizedBox(height: 16),
                    const InfoBanner(
                      text:
                          'Bildirim izni kapalı; hatırlatma gönderilemez. '
                          'Ayarlardan açabilirsin.',
                      tone: InfoBannerTone.warning,
                    ),
                  ],
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Notlar',
                    controller: _notes,
                    validator: notesError,
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    final page = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
    );
    return UnsavedChangesScope(hasChanges: _changed, child: page);
  }
}

/// Hazır başlık çipleri (PNG 19).
const quickTitles = ['Rutin kontrol', 'Ultrason', 'Kan tahlili'];

/// "2 Aralık Çarşamba, 10:30": bildirimin geleceği zaman (randevu − süre).
String reminderSentence(DateTime scheduledAt, int offsetMinutes) => DateFormat(
  'd MMMM EEEE, HH:mm',
  'tr_TR',
).format(scheduledAt.subtract(Duration(minutes: offsetMinutes)));

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    // Etiket üstte (AppTextField gibi); alan dolgulu, solda ikon (PNG 19).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Text(label, style: theme.titleSmall)),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          button: true,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              decoration: InputDecoration(prefixIcon: Icon(icon, size: 20)),
              child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ),
      ],
    );
  }
}

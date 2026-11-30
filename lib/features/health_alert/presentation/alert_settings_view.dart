import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../../../core/widgets/info_banner.dart';
import '../../tools/domain/local_models.dart';
import '../domain/heart_rate_alert.dart';

/// "Yakınına haber ver" ayarı (YT-S1, PNG 41). Alanlar boş başlar; uygulama
/// değer önermez. Anahtar yalnızca iki değer de geçerli ve kişi varken açılır.
class AlertSettingsView extends StatefulWidget {
  const AlertSettingsView({
    super.key,
    required this.rule,
    required this.contact,
    required this.onChanged,
    required this.onEditContact,
    required this.onTrial,
    this.userName,
    this.lastTriggeredAt,
    this.now,
  });

  final HeartRateAlertRule rule;
  final EmergencyContact? contact;
  final String? userName;
  final ValueChanged<HeartRateAlertRule> onChanged;
  final VoidCallback onEditContact;
  final VoidCallback onTrial;

  /// Son gerçek uyarı ve şimdiki an: 30 dk soğuma sürüyorsa ekranda yazar.
  final DateTime? lastTriggeredAt;
  final DateTime? now;

  /// "Son uyarı 08:12 · yeni uyarı en erken 08:42"; soğuma yoksa `null`.
  static String? cooldownText(DateTime? last, DateTime? now) {
    if (last == null || now == null) return null;
    final until = last.add(alertCooldown);
    if (!now.isBefore(until)) return null;
    String hm(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return 'Son uyarı ${hm(last)} · yeni uyarı en erken ${hm(until)}';
  }

  static const intro =
      'Saatindeki nabız, senin belirlediğin sınırı uzun süre aşarsa önce '
      'sana sorulur; cevap vermezsen yakınına mesaj hazırlanır.';
  static const thresholdNote =
      'Sınırı doktorunla konuşarak belirle. Uygulama hazır bir değer önermez.';
  static const messageNote = 'Mesaja sağlık değeri ya da konum eklenmez.';

  @override
  State<AlertSettingsView> createState() => _AlertSettingsViewState();
}

class _AlertSettingsViewState extends State<AlertSettingsView> {
  late final _bpm = TextEditingController(
    text: widget.rule.thresholdBpm?.toString() ?? '',
  );
  late final _min = TextEditingController(
    text: widget.rule.minutes?.toString() ?? '',
  );

  @override
  void dispose() {
    _bpm.dispose();
    _min.dispose();
    super.dispose();
  }

  int? get _bpmValue => int.tryParse(_bpm.text.trim());
  int? get _minValue => int.tryParse(_min.text.trim());

  /// Değer değişince kaydeder; geçersiz olursa kural kapanır.
  void _fieldsChanged() {
    final next = HeartRateAlertRule(
      enabled: widget.rule.enabled,
      thresholdBpm: _bpmValue,
      minutes: _minValue,
    );
    widget.onChanged(
      HeartRateAlertRule(
        enabled: next.enabled && next.isComplete && widget.contact != null,
        thresholdBpm: next.thresholdBpm,
        minutes: next.minutes,
      ),
    );
    setState(() {});
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String unit,
    required String? Function(int?) validator,
  }) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(label, style: theme.titleSmall)),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? null : validator(int.tryParse(v!)),
            onChanged: (_) => _fieldsChanged(),
            decoration: InputDecoration(suffixText: unit, errorMaxLines: 3),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final contact = widget.contact;
    final complete = HeartRateAlertRule(
      thresholdBpm: _bpmValue,
      minutes: _minValue,
    ).isComplete;
    final canEnable = complete && contact != null;
    final minutes = _minValue;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AppCard(
          tone: AppCardTone.dark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  widget.rule.enabled ? 'Açık' : 'Kapalı',
                  style: theme.titleLarge?.copyWith(color: AppColors.white),
                ),
                value: widget.rule.enabled,
                onChanged: canEnable
                    ? (v) => widget.onChanged(
                        HeartRateAlertRule(
                          enabled: v,
                          thresholdBpm: _bpmValue,
                          minutes: _minValue,
                        ),
                      )
                    : null,
              ),
              Text(AlertSettingsView.intro),
              if (AlertSettingsView.cooldownText(
                    widget.lastTriggeredAt,
                    widget.now,
                  )
                  case final cooldown?) ...[
                const SizedBox(height: 8),
                Text(
                  cooldown,
                  key: const Key('alert-cooldown'),
                  style: theme.bodySmall?.copyWith(color: AppColors.white),
                ),
              ],
              if (!canEnable) ...[
                const SizedBox(height: 8),
                Text(
                  contact == null
                      ? 'Açmak için önce acil durum kişisi ekle.'
                      : 'Açmak için iki değeri de yaz.',
                  style: theme.bodySmall?.copyWith(color: AppColors.white),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Ne zaman?', style: theme.titleLarge),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _field(
                label: 'Nabız şunun üstünde',
                controller: _bpm,
                unit: 'atım/dk',
                validator: HeartRateAlertRule.thresholdError,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(
                label: 'En az şu kadar',
                controller: _min,
                unit: 'dakika',
                validator: HeartRateAlertRule.minutesError,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const DisclaimerText(AlertSettingsView.thresholdNote),
        const SizedBox(height: 24),
        Text('Kime?', style: theme.titleLarge),
        const SizedBox(height: 12),
        if (contact == null)
          AppButton(
            label: 'Önce acil durum kişisi ekle',
            variant: AppButtonVariant.secondary,
            onPressed: widget.onEditContact,
          )
        else
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.peach,
                  foregroundColor: AppColors.deep,
                  child: Text(contact.name.characters.first.toUpperCase()),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(contact.name, style: theme.titleMedium),
                      Text(
                        [?contact.relation, contact.phone].join(' · '),
                        style: theme.bodySmall,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: widget.onEditContact,
                  child: const Text('Değiştir'),
                ),
              ],
            ),
          ),
        const SizedBox(height: 24),
        Text('Gidecek mesaj', style: theme.titleLarge),
        const SizedBox(height: 12),
        AppCard(
          tone: AppCardTone.sand,
          child: Text(
            // Süre yazılmadıysa "… dakikadır" gösterilir.
            minutes == null
                ? alertMessage(
                    minutes: 0,
                    userName: widget.userName,
                  ).replaceFirst('0 dakikadır', '… dakikadır')
                : alertMessage(minutes: minutes, userName: widget.userName),
            style: theme.bodyMedium,
          ),
        ),
        const SizedBox(height: 8),
        const DisclaimerText(AlertSettingsView.messageNote),
        const SizedBox(height: 16),
        const InfoBanner(
          text: alertMedicalNote,
          tone: InfoBannerTone.warning,
          icon: Icons.warning_amber_outlined,
        ),
        const SizedBox(height: 16),
        AppButton(
          label: 'Deneme uyarısı gönder',
          icon: Icons.notifications_none_outlined,
          variant: AppButtonVariant.secondary,
          onPressed: canEnable ? widget.onTrial : null,
        ),
      ],
    );
  }
}

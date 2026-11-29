import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/eyebrow.dart';
import '../../../core/widgets/section_header.dart';
import '../domain/home_format.dart';

/// Ana sayfa: tarih ve selamlama, gebelik kartı, sıradaki randevu, haftalık
/// içerik ve "Kayıt ekle". Veri ve davranış dışarıdan gelir.
class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    required this.now,
    this.displayName,
    this.onOpenProfile,
    this.pregnancySection,
    this.appointmentSection,
    this.weeklyContentSection,
    this.onAddWeight,
    this.onAddPressure,
    this.onAddSymptom,
    this.onAddQuestion,
  });

  /// "Şimdi" (yerel saat): tarih satırı ve selamlama bundan üretilir.
  final DateTime now;
  final String? displayName;
  final VoidCallback? onOpenProfile;
  final Widget? pregnancySection;
  final Widget? appointmentSection;
  final Widget? weeklyContentSection;
  final VoidCallback? onAddWeight;
  final VoidCallback? onAddPressure;
  final VoidCallback? onAddSymptom;
  final VoidCallback? onAddQuestion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = displayName?.trim();
    final greeting = greetingFor(now);
    final title = name == null || name.isEmpty ? greeting : '$greeting, $name';
    final sections = [
      pregnancySection,
      appointmentSection,
      weeklyContentSection,
    ].whereType<Widget>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(DateFormat('EEEE, d MMMM', 'tr_TR').format(now)),
                      const SizedBox(height: 8),
                      Text(title, style: theme.textTheme.headlineMedium),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _ProfileShortcut(name: name, onTap: onOpenProfile),
              ],
            ),
            const SizedBox(height: 20),
            for (final section in sections) ...[
              section,
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 12),
            const SectionHeader(title: 'Kayıt ekle'),
            const SizedBox(height: 12),
            Row(
              children: [
                _QuickAdd(
                  icon: Icons.monitor_weight_outlined,
                  label: 'Kilo',
                  onTap: onAddWeight,
                ),
                const SizedBox(width: 8),
                _QuickAdd(
                  icon: Icons.speed_outlined,
                  label: 'Tansiyon',
                  onTap: onAddPressure,
                ),
                const SizedBox(width: 8),
                _QuickAdd(
                  icon: Icons.sticky_note_2_outlined,
                  label: 'Belirti',
                  onTap: onAddSymptom,
                ),
                const SizedBox(width: 8),
                _QuickAdd(
                  icon: Icons.help_outline,
                  label: 'Soru',
                  onTap: onAddQuestion,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 44'lük daire profil kısayolu: ad baş harfi (Fraunces) ya da kişi ikonu.
class _ProfileShortcut extends StatelessWidget {
  const _ProfileShortcut({required this.name, required this.onTap});

  final String? name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final initial = initialOf(name);
    return Semantics(
      button: true,
      label: 'Profil',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.stone),
          ),
          child: initial.isEmpty
              ? const Icon(Icons.person_outline, size: 22)
              : Text(
                  initial,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontSize: 18),
                ),
        ),
      ),
    );
  }
}

/// "Kayıt ekle" kare düğmesi: ikon `primary` 20, etiket 13 w600.
class _QuickAdd extends StatelessWidget {
  const _QuickAdd({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.stone),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 20, color: AppColors.primary),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontSize: 13),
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

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../core/platform/screen_awake.dart';
import '../data/daily_reminder_scheduler.dart';
import '../domain/daily_reminders.dart';
import 'daily_reminders_providers.dart';
import 'daily_reminders_section.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/eyebrow.dart';
import '../../content/presentation/emergency_call_button.dart';
import '../../pregnancy/presentation/pregnancy_summary_provider.dart';
import '../domain/contraction_timer.dart';
import '../domain/kick_counter.dart';
import '../domain/local_models.dart';
import 'baby_names_view.dart';
import 'birth_plan_view.dart';
import 'breathing_view.dart';
import 'contraction_timer_view.dart';
import 'emergency_contact_view.dart';
import 'kick_counter_view.dart';
import 'routine_view.dart';
import 'tools_providers.dart';
import 'water_view.dart';

/// Araçlar sekmesi (yeni tasarım, PNG 29): üstte hafta ve başlık, koyu acil
/// kartı, ardından kullanım anına göre gruplar.
class ToolsView extends StatelessWidget {
  const ToolsView({
    super.key,
    required this.onOpen,
    this.emergencyAction,
    this.infoItems = const [],
    this.weekLabel,
  });

  /// Dokunulan aracın rotası (kısa ad ya da `/` ile başlayan tam yol).
  final void Function(String route) onOpen;

  /// En üstte acil durum alanı: 112 ve kayıtlı yakını ara.
  final Widget? emergencyAction;

  /// Gruplara dağıtılan giriş satırları (hazırlık, rapor, tehlike).
  final List<ToolInfoItem> infoItems;

  /// Başlığın üstündeki etiket ("24. hafta"); gebelik yoksa `null`.
  final String? weekLabel;

  /// Grup başlıkları ve sıraları (rota ya da kısa ad). Listede olmayan bir
  /// araç "Diğer" grubuna düşer; böylece hiçbir giriş kaybolmaz.
  static const groups = [
    ('Hazırlık', ['/ana-sayfa/hazirlik', 'dogum-plani', 'yakin']),
    ('Her gün', ['su', 'rutin']),
    ('Kendin için', ['isimler']),
    ('Bilgi', ['/ana-sayfa/tehlike-isaretleri', '/ana-sayfa/rapor']),
  ];

  /// "Doğuma yaklaşırken" grubunun araçları (büyük kartlar).
  static const _birthRoutes = ['kasilma', 'tekme', 'nefes'];

  static const items = [
    (
      title: 'Kasılma zamanlayıcı',
      text: 'Kasılmanın süresini ve aralığını ölç.',
      icon: Icons.timer_outlined,
      route: 'kasilma',
    ),
    (
      title: 'Tekme sayacı',
      text: 'Bebeğinin hareketlerini say.',
      icon: Icons.touch_app_outlined,
      route: 'tekme',
    ),
    (
      title: 'Nefes egzersizi',
      text: 'Yönlendirmeli, sakinleştirici nefes.',
      icon: Icons.air_outlined,
      route: 'nefes',
    ),
    (
      title: 'Yakınımı ara',
      text: 'Acil durumda aranacak kişiyi kaydet.',
      icon: Icons.contact_phone_outlined,
      route: 'yakin',
    ),
    (
      title: 'Doğum planım',
      text: 'Tercihlerini seç, notlarını ekle.',
      icon: Icons.assignment_outlined,
      route: 'dogum-plani',
    ),
    (
      title: 'Su takibi',
      text: 'Bugün kaç bardak içtin?',
      icon: Icons.water_drop_outlined,
      route: 'su',
    ),
    (
      title: 'Günlük rutin',
      text: 'Kendi maddelerini her gün işaretle.',
      icon: Icons.task_alt_outlined,
      route: 'rutin',
    ),
    (
      title: 'Bebek isimleri',
      text: 'Aklındaki isimleri listele, favori yap.',
      icon: Icons.child_care_outlined,
      route: 'isimler',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tools = {for (final t in items) t.route: t};
    final rows = <String, _ToolRow>{
      for (final t in items)
        if (!_birthRoutes.contains(t.route))
          t.route: _ToolRow(t.title, t.text, t.icon, t.route),
      for (final i in infoItems)
        i.route: _ToolRow(i.title, null, i.icon, i.route),
    };
    final placed = <String>{};
    final grouped = [
      for (final (title, routes) in groups)
        (title, [for (final r in routes) ?rows[r]]),
    ];
    for (final (_, list) in grouped) {
      placed.addAll(list.map((r) => r.route));
    }
    final others = [
      for (final r in rows.values)
        if (!placed.contains(r.route)) r,
    ];

    Widget birthCard(String route, AppCardTone tone, {bool wide = false}) {
      final t = tools[route]!;
      final text = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(t.text, style: theme.textTheme.bodySmall),
        ],
      );
      return AppCard(
        tone: tone,
        padding: const EdgeInsets.all(16),
        onTap: () => onOpen(route),
        child: wide
            ? Row(
                children: [
                  _WhiteIconBox(t.icon),
                  const SizedBox(width: 16),
                  Expanded(child: text),
                  const Icon(Icons.chevron_right),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _WhiteIconBox(t.icon),
                  const SizedBox(height: 24),
                  text,
                ],
              ),
      );
    }

    final hasBirth = _birthRoutes.every(tools.containsKey);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          if (weekLabel case final week?) Eyebrow(week),
          Text('Araçlar', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 16),
          if (emergencyAction case final action?) ...[
            action,
            const SizedBox(height: 12),
          ],
          if (hasBirth) ...[
            const _GroupTitle('Doğuma yaklaşırken'),
            birthCard('kasilma', AppCardTone.peach, wide: true),
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: birthCard('tekme', AppCardTone.sky)),
                  const SizedBox(width: 12),
                  Expanded(child: birthCard('nefes', AppCardTone.mint)),
                ],
              ),
            ),
          ],
          for (final (title, list) in [...grouped, ('Diğer', others)])
            if (list.isNotEmpty) ...[
              _GroupTitle(title),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, row) in list.indexed) ...[
                      if (i > 0) const Divider(),
                      _ToolTile(row: row, onTap: () => onOpen(row.route)),
                    ],
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}

class _ToolRow {
  const _ToolRow(this.title, this.text, this.icon, this.route);

  final String title;
  final String? text;
  final IconData icon;
  final String route;
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 12),
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );
}

class _WhiteIconBox extends StatelessWidget {
  const _WhiteIconBox(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, size: 24, color: AppColors.deep),
  );
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({required this.row, required this.onTap});

  final _ToolRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            IconBadge(icon: row.icon, tone: IconBadgeTone.sand),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.title, style: theme.textTheme.titleMedium),
                  if (row.text case final text?)
                    Text(text, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

/// Araçlar sekmesinin koyu acil kartı: 112 ve kayıtlı yakın yan yana. Yakın
/// kaydı yoksa ikinci düğme "Yakınını ekle" olur (PNG 29).
class ToolsEmergencyCard extends ConsumerWidget {
  const ToolsEmergencyCard({super.key, required this.onAddContact});

  final VoidCallback onAddContact;

  static const title = 'Acil durumda tek dokunuş';
  static const addContact = 'Yakınını ekle';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contact = ref.watch(emergencyContactProvider).value;
    final theme = Theme.of(context);
    // Temadaki ikincil düğme zemini beyaz; koyu kartta saydam olmalı.
    final onDark = OutlinedButton.styleFrom(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.white,
      side: BorderSide(color: AppColors.white.withValues(alpha: 0.4)),
    );
    final label = contact == null ? addContact : contact.callLabel;
    return AppCard(
      tone: AppCardTone.dark,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
              const Icon(Icons.warning_amber_outlined, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // 112 kendi genişliği kadar; kalan yer yakın düğmesinin (PNG 29).
              FilledButtonTheme(
                data: FilledButtonThemeData(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.deep,
                  ),
                ),
                child: const EmergencyCallButton(),
              ),
              const SizedBox(width: 8),
              Expanded(
                // Ad uzunsa düğmede kesilir; tam metin ipucunda.
                child: Tooltip(
                  message: label,
                  child: OutlinedButton.icon(
                    style: onDark,
                    onPressed: contact == null
                        ? onAddContact
                        : () => callContact(context, contact),
                    icon: Icon(
                      contact == null
                          ? Icons.person_add_alt_outlined
                          : Icons.phone_outlined,
                    ),
                    label: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Araçlar listesindeki giriş satırı (tam rota).
typedef ToolInfoItem = ({String title, IconData icon, String route});

const toolInfoItems = <ToolInfoItem>[
  (
    title: 'Hastane çantası',
    icon: Icons.luggage_outlined,
    route: '/ana-sayfa/hazirlik',
  ),
  (
    title: 'Doktor için rapor',
    icon: Icons.description_outlined,
    route: '/ana-sayfa/rapor',
  ),
  (
    title: 'Ne zaman hemen yardım almalısın?',
    icon: Icons.info_outline,
    route: '/ana-sayfa/tehlike-isaretleri',
  ),
];

class ToolsScreen extends ConsumerWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open(String route) =>
        context.go(route.startsWith('/') ? route : '/araclar/$route');
    final weeks = ref.watch(pregnancySummaryProvider).value?.weeks;
    // Sekme kökü: AppBar yok, başlık gövdede (plan §5.2-11).
    return Scaffold(
      body: ToolsView(
        onOpen: open,
        weekLabel: weeks == null ? null : '$weeks. hafta',
        emergencyAction: ToolsEmergencyCard(onAddContact: () => open('yakin')),
        infoItems: toolInfoItems,
      ),
    );
  }
}

class ContractionTimerScreen extends ConsumerWidget {
  const ContractionTimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kasılma zamanlayıcı')),
      body: AsyncValueView<ContractionTimerState>(
        value: ref.watch(contractionHistoryProvider),
        onRetry: () => ref.invalidate(contractionHistoryProvider),
        data: (history) => ContractionTimerView(
          now: ref.read(clockProvider).now,
          initial: history,
          onChanged: ref.read(contractionHistoryProvider.notifier).save,
        ),
      ),
    );
  }
}

class KickCounterScreen extends ConsumerWidget {
  const KickCounterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tekme sayacı')),
      body: AsyncValueView<KickCounterState>(
        value: ref.watch(kickCounterProvider),
        onRetry: () => ref.invalidate(kickCounterProvider),
        data: (kicks) => KickCounterView(
          now: ref.read(clockProvider).now,
          initial: kicks,
          onChanged: ref.read(kickCounterProvider.notifier).save,
        ),
      ),
    );
  }
}

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> {
  // Egzersiz sürerken ekran kararmasın (YT6.1); çıkınca normale döner.
  @override
  void initState() {
    super.initState();
    ScreenAwake.set(on: true);
  }

  @override
  void dispose() {
    ScreenAwake.set(on: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Tam ekran koyu an: çam zemin, açık durum çubuğu (plan §5.5-8).
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        appBar: AppBar(
          title: const Text('Nefes egzersizi'),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        body: const BreathingView(),
      ),
    );
  }
}

Future<bool> _launchTel(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Kayıtlı yakını arar; açılamazsa mesaj gösterir.
Future<void> callContact(
  BuildContext context,
  EmergencyContact contact, {
  EmergencyCallLauncher? launcher,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await (launcher ?? _launchTel)(contact.telUri);
  } on Object {
    opened = false;
  }
  if (!opened) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Arama ekranı açılamadı.')),
    );
  }
}

class EmergencyContactScreen extends ConsumerWidget {
  const EmergencyContactScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(emergencyContactProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Yakınımı ara')),
      body: AsyncValueView<EmergencyContact?>(
        value: ref.watch(emergencyContactProvider),
        onRetry: () => ref.invalidate(emergencyContactProvider),
        data: (contact) => EmergencyContactView(
          contact: contact,
          onSave: notifier.save,
          onClear: notifier.clear,
          onCall: (c) => callContact(context, c),
        ),
      ),
    );
  }
}

class BirthPlanScreen extends ConsumerWidget {
  const BirthPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(birthPlanProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Doğum planım')),
      body: AsyncValueView<BirthPlan>(
        value: ref.watch(birthPlanProvider),
        onRetry: () => ref.invalidate(birthPlanProvider),
        data: (plan) => BirthPlanView(
          plan: plan,
          onChoose: notifier.choose,
          onIncludeInReport: notifier.setIncludeInReport,
          onSaveNote: (note) async {
            await notifier.setNote(note);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Not kaydedildi.')));
          },
        ),
      ),
    );
  }
}

class WaterScreen extends ConsumerWidget {
  const WaterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(waterProvider.notifier);
    final today = todayKey(ref.read(clockProvider));
    // YT10: hatırlatıcılar yüklenemezse su sayacı yine çalışır.
    final settings = ref.watch(dailyReminderSettingsProvider).value;
    final log = ref.watch(vitaminLogProvider).value ?? const VitaminLog();
    final clock = ref.watch(clockProvider);

    Future<void> change(DailyReminderSettings next) async {
      final turningOn =
          (next.waterOn && !(settings?.waterOn ?? false)) ||
          (next.vitaminOn && !(settings?.vitaminOn ?? false));
      if (turningOn) {
        final messenger = ScaffoldMessenger.of(context);
        final granted = await ref
            .read(dailyReminderSchedulerProvider)
            .requestPermission();
        if (!granted) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text(
                'Bildirim izni kapalı; hatırlatma gönderilemez. '
                'Ayarlardan açabilirsin.',
              ),
            ),
          );
        }
      }
      await ref.read(dailyReminderSettingsProvider.notifier).save(next);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Su takibi')),
      body: AsyncValueView<WaterState>(
        value: ref.watch(waterProvider),
        onRetry: () => ref.invalidate(waterProvider),
        data: (water) => WaterView(
          count: water.countFor(today),
          goal: water.goal,
          onAdd: notifier.add,
          onGoalChanged: notifier.setGoal,
          waterReminder: settings == null
              ? null
              : WaterReminderRows(
                  settings: settings,
                  now: clock.now(),
                  onChanged: change,
                ),
          extra: settings == null
              ? const []
              : [
                  VitaminCard(
                    settings: settings,
                    log: log,
                    today: clock.today(),
                    onChanged: change,
                    onToggleToday: () =>
                        ref.read(vitaminLogProvider.notifier).toggleToday(),
                  ),
                  QuietHoursRow(settings: settings, onChanged: change),
                ],
        ),
      ),
    );
  }
}

class RoutineScreen extends ConsumerWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(routineProvider.notifier);
    final today = todayKey(ref.read(clockProvider));
    return Scaffold(
      appBar: AppBar(title: const Text('Günlük rutin')),
      body: AsyncValueView<RoutineState>(
        value: ref.watch(routineProvider),
        onRetry: () => ref.invalidate(routineProvider),
        data: (routine) => RoutineView(
          items: routine.items,
          done: routine.doneFor(today),
          onToggle: notifier.toggle,
          onAdd: notifier.add,
          onRemove: notifier.remove,
        ),
      ),
    );
  }
}

class BabyNamesScreen extends ConsumerWidget {
  const BabyNamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(babyNamesProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Bebek isimleri')),
      body: AsyncValueView<BabyNamesState>(
        value: ref.watch(babyNamesProvider),
        onRetry: () => ref.invalidate(babyNamesProvider),
        data: (state) => BabyNamesView(
          names: state.sorted,
          onAdd: notifier.add,
          onToggleFavorite: notifier.toggleFavorite,
          onRemove: notifier.remove,
        ),
      ),
    );
  }
}

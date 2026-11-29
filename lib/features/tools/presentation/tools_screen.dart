import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../content/presentation/emergency_call_button.dart';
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
import 'contact_call_button.dart';
import 'tools_providers.dart';
import 'water_view.dart';

/// Araçlar listesi: kasılma zamanlayıcı, tekme sayacı, nefes egzersizi.
class ToolsView extends StatelessWidget {
  const ToolsView({
    super.key,
    required this.onOpen,
    this.emergencyAction,
    this.infoItems = const [],
  });

  /// Dokunulan aracın rotası (kısa ad ya da `/` ile başlayan tam yol).
  final void Function(String route) onOpen;

  /// En üstte acil durum alanı: 112 ve kayıtlı yakını ara.
  final Widget? emergencyAction;

  /// Araç listesinin altındaki giriş satırları (hazırlık, rapor, tehlike).
  final List<ToolInfoItem> infoItems;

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

  static const _colors = [
    AppColors.butter,
    AppColors.peach,
    AppColors.aqua,
    AppColors.peach,
    AppColors.butter,
    AppColors.aqua,
    AppColors.butter,
    AppColors.peach,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (emergencyAction case final action?) ...[
            action,
            const SizedBox(height: 16),
          ],
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: AppCard(
                color: _colors[i],
                padding: const EdgeInsets.all(20),
                onTap: () => onOpen(items[i].route),
                child: Row(
                  children: [
                    IconBadge(icon: items[i].icon),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            items[i].title,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(items[i].text),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          for (final info in infoItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: AppCard(
                onTap: () => onOpen(info.route),
                child: Row(
                  children: [
                    IconBadge(icon: info.icon),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        info.title,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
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

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Araçlar')),
      body: ToolsView(
        onOpen: (route) =>
            context.go(route.startsWith('/') ? route : '/araclar/$route'),
        emergencyAction: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [EmergencyCallButton(), ContactCallButton()],
        ),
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

class BreathingScreen extends StatelessWidget {
  const BreathingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nefes egzersizi')),
      body: const BreathingView(),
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

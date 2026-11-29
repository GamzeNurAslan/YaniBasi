import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';
import 'breathing_view.dart';
import 'contraction_timer_view.dart';
import 'kick_counter_view.dart';

/// Araçlar listesi: kasılma zamanlayıcı, tekme sayacı, nefes egzersizi.
class ToolsView extends StatelessWidget {
  const ToolsView({super.key, required this.onOpen});

  final void Function(String route) onOpen;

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
  ];

  static const _colors = [AppColors.butter, AppColors.peach, AppColors.aqua];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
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
        ],
      ),
    );
  }
}

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Araçlar')),
      body: ToolsView(
        onOpen: (route) => context.go('/ana-sayfa/araclar/$route'),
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
      body: ContractionTimerView(now: ref.read(clockProvider).now),
    );
  }
}

class KickCounterScreen extends ConsumerWidget {
  const KickCounterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tekme sayacı')),
      body: KickCounterView(now: ref.read(clockProvider).now),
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

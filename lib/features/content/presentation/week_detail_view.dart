import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/eyebrow.dart';
import '../domain/disclaimers.dart';
import '../domain/weekly_content.dart';

/// Bir haftanın kaynaklı içeriği. Yalnızca `published` içerik gösterilir.
///
/// `onSelectWeek` verilirse üstte hafta çipleri (4–40) ve altta önceki/sonraki
/// hafta düğmeleri çıkar; `currentWeek` kullanıcının bu haftasıdır (kil nokta).
class WeekDetailView extends StatelessWidget {
  const WeekDetailView({
    super.key,
    required this.week,
    required this.content,
    required this.sources,
    required this.onOpenSource,
    this.onSelectWeek,
    this.currentWeek,
  });

  final int week;
  final WeekContent? content;
  final List<ContentSource> sources;
  final void Function(Uri uri) onOpenSource;
  final void Function(int week)? onSelectWeek;
  final int? currentWeek;

  static const preparingMessage = 'Bu hafta için içerik hazırlanıyor.';
  static const firstWeek = 4;
  static const lastWeek = 40;

  @override
  Widget build(BuildContext context) {
    final item = content;
    final select = onSelectWeek;
    final published = item != null && item.status == ContentStatus.published;

    final body = published
        ? _Body(
            week: week,
            item: item,
            sources: sources,
            onOpenSource: onOpenSource,
            onSelectWeek: select,
            currentWeek: currentWeek,
          )
        : Column(
            children: [
              if (select != null)
                _WeekChips(
                  week: week,
                  currentWeek: currentWeek,
                  onSelect: select,
                ),
              const Expanded(child: EmptyState(message: preparingMessage)),
            ],
          );

    if (select == null) return body;
    return Column(
      children: [
        Expanded(child: body),
        BottomActionBar(
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: '${week - 1}. hafta',
                  icon: Icons.chevron_left,
                  variant: AppButtonVariant.secondary,
                  onPressed: week > firstWeek ? () => select(week - 1) : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: '${week + 1}. hafta',
                  icon: Icons.chevron_right,
                  variant: AppButtonVariant.secondary,
                  onPressed: week < lastWeek ? () => select(week + 1) : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.week,
    required this.item,
    required this.sources,
    required this.onOpenSource,
    required this.onSelectWeek,
    required this.currentWeek,
  });

  final int week;
  final WeekContent item;
  final List<ContentSource> sources;
  final void Function(Uri uri) onOpenSource;
  final void Function(int week)? onSelectWeek;
  final int? currentWeek;

  int get _trimester => week < 14 ? 1 : (week < 28 ? 2 : 3);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reviewedOn = item.reviewedOn;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (onSelectWeek != null) ...[
              _WeekChips(
                week: week,
                currentWeek: currentWeek,
                onSelect: onSelectWeek!,
              ),
              const SizedBox(height: 16),
            ],
            Eyebrow(
              '$_trimester. trimester'
              '${week == currentWeek ? ' · bu hafta' : ''}',
            ),
            const SizedBox(height: 8),
            Text(item.title, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 20),
            _Section(
              title: 'Bebeğin',
              body: item.baby,
              icon: Icons.child_care_outlined,
              tone: AppCardTone.peach,
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Sen',
              body: item.mother,
              icon: Icons.person_outline,
              tone: AppCardTone.sky,
            ),
            if (item.tips.isNotEmpty) ...[
              const SizedBox(height: 28),
              Text('Öneriler', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < item.tips.length; i++) ...[
                      if (i > 0) const Divider(),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 28,
                              child: Text(
                                '${i + 1}',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: AppColors.clay,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(item.tips[i])),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (sources.isNotEmpty) ...[
              const SizedBox(height: 28),
              Text('Kaynaklar', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              for (final source in sources)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    onTap: () => onOpenSource(Uri.parse(source.url)),
                    child: Row(
                      children: [
                        const Icon(Icons.menu_book_outlined, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                source.title,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                source.publisher,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.open_in_new_outlined),
                      ],
                    ),
                  ),
                ),
            ],
            if (reviewedOn != null) ...[
              const SizedBox(height: 16),
              Text(
                'Son gözden geçirme: '
                '${DateFormat('d MMMM y', 'tr_TR').format(reviewedOn)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 16),
            const DisclaimerText(Disclaimers.contentReview),
            const SizedBox(height: 8),
            const DisclaimerText(Disclaimers.general),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Yatay kaydırılan hafta çipleri (4–40); kullanıcının haftasında kil nokta.
/// Açılışta seçili hafta görünür olacak şekilde kaydırılır.
class _WeekChips extends StatefulWidget {
  const _WeekChips({
    required this.week,
    required this.currentWeek,
    required this.onSelect,
  });

  final int week;
  final int? currentWeek;
  final void Function(int week) onSelect;

  @override
  State<_WeekChips> createState() => _WeekChipsState();
}

class _WeekChipsState extends State<_WeekChips> {
  // Çip ≈ 52 dp + 8 dp aralık; seçiliyi sola yakın tutmak için biraz geri.
  late final ScrollController _controller = ScrollController(
    initialScrollOffset: ((widget.week - WeekDetailView.firstWeek) * 60.0 - 100)
        .clamp(0.0, double.infinity),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final week = widget.week;
    final currentWeek = widget.currentWeek;
    final onSelect = widget.onSelect;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: WeekDetailView.lastWeek - WeekDetailView.firstWeek + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final n = WeekDetailView.firstWeek + index;
          return ChoiceChip(
            selected: n == week,
            onSelected: (_) => onSelect(n),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(n == week ? '$n. hafta' : '$n'),
                if (n == currentWeek) ...[
                  const SizedBox(width: 6),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.clay,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.body,
    required this.icon,
    required this.tone,
  });

  final String title;
  final String body;
  final IconData icon;
  final AppCardTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      tone: tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: AppColors.deep),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
            ],
          ),
          const SizedBox(height: 12),
          Text(body, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

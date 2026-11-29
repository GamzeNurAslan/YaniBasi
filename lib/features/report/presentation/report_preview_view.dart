import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/app_button.dart';
import 'package:yanibasi_app/core/widgets/bottom_action_bar.dart';
import 'package:yanibasi_app/core/widgets/empty_state.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';
import 'package:yanibasi_app/features/report/domain/report_format.dart';

/// Rapor önizleme (PNG 25): kum zeminde beyaz kâğıt; alt çubukta "Paylaş".
/// Önizleme mekanizması aynı (metin özet); yalnızca çerçeve değişti.
class ReportPreviewView extends StatelessWidget {
  const ReportPreviewView({
    super.key,
    required this.data,
    this.onShare,
    this.isGenerating = false,
  });

  final ReportData data;

  /// `null` iken "Paylaş" devre dışıdır.
  final VoidCallback? onShare;
  final bool isGenerating;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Rapor önizleme'),
        backgroundColor: AppColors.paper,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: data.isEmpty
                  ? const EmptyState(message: 'Bu aralıkta kayıt yok.')
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: _Paper(child: _ReportContent(data: data)),
                    ),
            ),
            BottomActionBar(
              child: AppButton(
                label: 'Paylaş',
                icon: Icons.share_outlined,
                onPressed: data.isEmpty || isGenerating || onShare == null
                    ? null
                    : onShare,
                isLoading: isGenerating,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Beyaz kâğıt: köşe 8, ince `stone` kenar (gölge yok).
class _Paper extends StatelessWidget {
  const _Paper({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.stone),
      ),
      child: child,
    );
  }
}

class _ReportContent extends StatelessWidget {
  const _ReportContent({required this.data});

  final ReportData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final pregnancy = data.pregnancy;
    final small = theme.bodySmall;
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        title,
        style: theme.titleSmall?.copyWith(color: AppColors.primary),
      ),
    );
    Widget line(Widget child) => Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.stone)),
      ),
      child: child,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Yanıbaşı kişisel kayıt özeti',
                style: theme.titleLarge?.copyWith(fontFamily: 'Fraunces'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Oluşturulma tarihi: ${formatReportDate(data.generatedAt)}',
          style: small,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (data.displayName case final name?) Text('Ad: $name'),
              if (pregnancy != null) ...[
                Text('Gebelik: ${pregnancy.weeks} hafta ${pregnancy.days} gün'),
                Text(
                  'Tahmini doğum tarihi: ${formatReportDate(pregnancy.edd)}',
                ),
              ],
              Text(
                'Aralık: ${formatReportDate(data.options.from)} - '
                '${formatReportDate(data.options.to)}',
              ),
            ],
          ),
        ),
        if (data.measurements.isNotEmpty) ...[
          section('Ölçümler'),
          for (final m in data.measurements)
            line(
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(formatReportDate(m.measuredAt), style: small),
                  ),
                  Expanded(flex: 3, child: Text(m.type.label)),
                  Expanded(
                    flex: 3,
                    child: Text(
                      reportMeasurementValue(m),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
        ],
        if (data.appointments.isNotEmpty) ...[
          section('Randevular'),
          for (final entry in data.appointments)
            line(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.appointment.title,
                          style: theme.titleSmall,
                        ),
                      ),
                      Text(
                        formatReportDate(entry.appointment.scheduledAt),
                        style: small,
                      ),
                    ],
                  ),
                  for (final question in entry.questions) ...[
                    const SizedBox(height: 4),
                    Text(question.question),
                    if (question.answerNote case final note?)
                      Text('Not: $note', style: small),
                  ],
                ],
              ),
            ),
        ],
        if (data.hasBirthPlan) ...[
          section('Doğum planı'),
          for (final l in reportBirthPlanLines(data))
            Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(l)),
        ],
        const SizedBox(height: 20),
        Text(
          'Bu rapor kişisel kayıtlardan oluşturulmuştur, '
          'tıbbi değerlendirme içermez.',
          style: small,
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:yanibasi_app/core/widgets/app_button.dart';
import 'package:yanibasi_app/core/widgets/app_card.dart';
import 'package:yanibasi_app/core/widgets/empty_state.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';
import 'package:yanibasi_app/features/report/domain/report_format.dart';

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
      appBar: AppBar(title: const Text('Rapor önizleme')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: data.isEmpty
                  ? const EmptyState(message: 'Bu aralıkta kayıt yok.')
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: _ReportContent(data: data),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: AppButton(
                label: 'Paylaş',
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

class _ReportContent extends StatelessWidget {
  const _ReportContent({required this.data});

  final ReportData data;

  @override
  Widget build(BuildContext context) {
    final pregnancy = data.pregnancy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Yanıbaşı kişisel kayıt özeti',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text('Oluşturulma tarihi: ${formatReportDate(data.generatedAt)}'),
        if (data.displayName case final name?) ...[
          const SizedBox(height: 4),
          Text('Ad: $name'),
        ],
        if (pregnancy != null) ...[
          const SizedBox(height: 4),
          Text('Gebelik: ${pregnancy.weeks} hafta ${pregnancy.days} gün'),
          Text('Tahmini doğum tarihi: ${formatReportDate(pregnancy.edd)}'),
        ],
        const SizedBox(height: 4),
        Text(
          'Aralık: ${formatReportDate(data.options.from)} - '
          '${formatReportDate(data.options.to)}',
        ),
        if (data.measurements.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'Ölçümler',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              children: data.measurements
                  .map(
                    (measurement) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(measurement.type.label),
                      subtitle: Text(formatReportDate(measurement.measuredAt)),
                      trailing: Text(reportMeasurementValue(measurement)),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
        if (data.appointments.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'Randevular',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...data.appointments.map(
            (entry) => AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.appointment.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(formatReportDate(entry.appointment.scheduledAt)),
                  for (final question in entry.questions) ...[
                    const SizedBox(height: 8),
                    Text(question.question),
                    if (question.answerNote case final note?)
                      Text('Yanıt: $note'),
                  ],
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        const Text(
          'Bu rapor kişisel kayıtlardan oluşturulmuştur, '
          'tıbbi değerlendirme içermez.',
        ),
      ],
    );
  }
}

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';

import 'report_pdf_builder.dart';

/// PDF'i geçici klasöre yazıp sistem paylaşım penceresini açar. Paylaşımı
/// kullanıcı başlatır; dosya hiçbir sunucuya gönderilmez. Dosya adı, diyalog
/// ve silme M5.1'de eklenir.
Future<void> shareReportPdf(Uint8List bytes, {required DateTime now}) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/yanibasi-rapor.pdf');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path, mimeType: 'application/pdf')]),
  );
}

/// Raporu PDF'e çevirip paylaşır; testlerde sahteyle değiştirilir.
typedef ReportSharer = Future<void> Function(
  ReportData data, {
  required DateTime now,
});

Future<void> _buildAndShare(ReportData data, {required DateTime now}) async {
  final regular = pw.Font.ttf(
    await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'),
  );
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'),
  );
  final bytes = await buildReportPdf(data, regular: regular, bold: bold);
  await shareReportPdf(bytes, now: now);
}

final reportSharerProvider = Provider<ReportSharer>((ref) => _buildAndShare);

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';

import 'report_pdf_builder.dart';

/// Dosya adı kişisel veri içermez: `yanibasi-rapor-YYYYMMDD.pdf`.
String reportFileName(DateTime now) =>
    'yanibasi-rapor-${now.year.toString().padLeft(4, '0')}'
    '${now.month.toString().padLeft(2, '0')}'
    '${now.day.toString().padLeft(2, '0')}.pdf';

/// PDF'i [dir] altına yazar, [share] ile paylaştırır; paylaşım bitince, iptal
/// edilince veya hata olunca dosyayı siler.
Future<void> shareReportFile(
  Uint8List bytes, {
  required DateTime now,
  required Directory dir,
  required Future<void> Function(String path) share,
}) async {
  final file = File('${dir.path}/${reportFileName(now)}');
  await file.writeAsBytes(bytes, flush: true);
  try {
    await share(file.path);
  } finally {
    try {
      if (file.existsSync()) await file.delete();
    } catch (_) {}
  }
}

/// PDF'i geçici klasöre yazıp sistem paylaşım penceresini açar. Paylaşımı
/// kullanıcı başlatır; dosya hiçbir sunucuya gönderilmez.
Future<void> shareReportPdf(Uint8List bytes, {required DateTime now}) async {
  await shareReportFile(
    bytes,
    now: now,
    dir: await getTemporaryDirectory(),
    share: (path) => SharePlus.instance.share(
      ShareParams(files: [XFile(path, mimeType: 'application/pdf')]),
    ),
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

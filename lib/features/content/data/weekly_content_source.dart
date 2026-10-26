import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/weekly_content.dart';

/// Uygulamayla gelen haftalık içerik dosyasını okur (ADR-006: yerel JSON).
class WeeklyContentSource {
  WeeklyContentSource(this._bundle);

  final AssetBundle _bundle;

  static const _path = 'assets/content/weekly_tr.json';

  Future<WeeklyContentFile> load() async {
    final raw = await _bundle.loadString(_path);
    return WeeklyContentFile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

final weeklyContentSourceProvider = Provider<WeeklyContentSource>(
  (ref) => WeeklyContentSource(rootBundle),
);

final weeklyContentProvider = FutureProvider<WeeklyContentFile>(
  (ref) => ref.watch(weeklyContentSourceProvider).load(),
);

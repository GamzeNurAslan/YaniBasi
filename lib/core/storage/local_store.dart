import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Cihazda tutulan basit anahtar-değer deposu. Hiçbir şey sunucuya gitmez.
///
/// Anahtarlar kullanıcıya özeldir ([userKey]); değerler loglanmaz.
abstract interface class LocalStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> remove(String key);
}

/// `<userId>/<ad>` biçiminde kullanıcıya özel anahtar.
String userKey(String? userId, String name) => '${userId ?? '_'}/$name';

/// Bellekte tutar; testlerde ve dosya yazılamayan ortamlarda (web) kullanılır.
class InMemoryLocalStore implements LocalStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> remove(String key) async => _data.remove(key);
}

/// Uygulama belgeleri klasöründeki tek bir JSON dosyasına yazar. Dosya
/// kullanılamazsa (ör. web) bellek deposuna düşer; uygulama çökmez.
class FileLocalStore implements LocalStore {
  FileLocalStore({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directory;
  final InMemoryLocalStore _fallback = InMemoryLocalStore();
  Map<String, String>? _cache;
  File? _file;
  bool _useFallback = false;

  Future<Map<String, String>?> _load() async {
    if (_useFallback) return null;
    final cached = _cache;
    if (cached != null) return cached;
    try {
      final dir = await _directory();
      final file = File('${dir.path}/yanibasi_local.json');
      _file = file;
      var data = <String, String>{};
      if (await file.exists()) {
        try {
          final decoded = jsonDecode(await file.readAsString());
          if (decoded is Map) {
            data = {
              for (final e in decoded.entries)
                if (e.value is String) e.key.toString(): e.value as String,
            };
          }
        } on FormatException {
          data = {};
        }
      }
      return _cache = data;
    } on Object {
      _useFallback = true;
      return null;
    }
  }

  Future<void> _save(Map<String, String> data) async {
    try {
      await _file!.writeAsString(jsonEncode(data), flush: true);
    } on Object {
      // Yazılamazsa değer bu oturumda bellekte kalır.
    }
  }

  @override
  Future<String?> read(String key) async {
    final data = await _load();
    return data == null ? _fallback.read(key) : data[key];
  }

  @override
  Future<void> write(String key, String value) async {
    final data = await _load();
    if (data == null) return _fallback.write(key, value);
    data[key] = value;
    await _save(data);
  }

  @override
  Future<void> remove(String key) async {
    final data = await _load();
    if (data == null) return _fallback.remove(key);
    data.remove(key);
    await _save(data);
  }
}

/// Varsayılan bellek deposudur; uygulama açılırken [FileLocalStore] ile
/// değiştirilir (`lib/main.dart`). Böylece testler diske dokunmaz.
final localStoreProvider = Provider<LocalStore>((ref) => InMemoryLocalStore());

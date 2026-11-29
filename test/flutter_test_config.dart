import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Widget testleri `pubspec.yaml` yazı tiplerini kendiliğinden yüklemez; yüklenmezse
/// DM Sans ve Fraunces yerine her harfi kare çizen test fontu kullanılır ve
/// düzen gerçekte olduğundan çok geniş çıkar. Bu yüzden dosyalar burada yüklenir.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _load('DMSans', const [
    'DMSans-Regular.ttf',
    'DMSans-Medium.ttf',
    'DMSans-SemiBold.ttf',
    'DMSans-Bold.ttf',
  ]);
  await _load('Fraunces', const [
    'Fraunces72pt-Regular.ttf',
    'Fraunces72pt-SemiBold.ttf',
  ]);
  await testMain();
}

Future<void> _load(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = await File('assets/fonts/$f').readAsBytes();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

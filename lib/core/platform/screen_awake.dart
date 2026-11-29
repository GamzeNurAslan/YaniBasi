import 'package:flutter/services.dart';

/// Ekranın kendiliğinden kararmasını açar/kapatır (YT6.1, nefes egzersizi).
///
/// Android'de `MainActivity` pencereye `FLAG_KEEP_SCREEN_ON` koyar; yeni paket
/// ya da izin gerekmez. Kanal yoksa (testler, başka platform) sessizce geçer.
class ScreenAwake {
  const ScreenAwake._();

  static const channel = MethodChannel('yanibasi/screen');

  static Future<void> set({required bool on}) async {
    try {
      await channel.invokeMethod<void>('keepOn', on);
    } on MissingPluginException {
      // Kanal yok: ekran normal davranır.
    } on PlatformException {
      // Pencere yok: ekran normal davranır.
    }
  }
}

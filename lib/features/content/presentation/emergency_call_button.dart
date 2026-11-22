import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/emergency.dart';

/// Arama ekranını açan fonksiyon; açılamadıysa `false` döner.
typedef EmergencyCallLauncher = Future<bool> Function(Uri uri);

/// "112'yi ara": telefonun arama ekranını 112 yazılı açar.
class EmergencyCallButton extends StatelessWidget {
  const EmergencyCallButton({super.key, this.onCall});

  static const label = "112'yi ara";
  static const failureMessage =
      "Arama ekranı açılamadı. 112'yi telefonundan ara.";

  /// Testlerde aramayı değiştirmek için; boşsa `launchUrl` kullanılır.
  final EmergencyCallLauncher? onCall;

  static Future<bool> _launch(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  Future<void> _call(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await (onCall ?? _launch)(emergencyCallUri);
    } on Object {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(const SnackBar(content: Text(failureMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '112 acil çağrı numarası için arama ekranını aç',
      excludeSemantics: true,
      child: FilledButton.icon(
        onPressed: () => _call(context),
        icon: const Icon(Icons.call_outlined),
        label: const Text(label),
      ),
    );
  }
}

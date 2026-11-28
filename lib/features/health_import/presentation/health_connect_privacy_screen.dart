import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../domain/health_connect_privacy.dart';
import 'health_connect_privacy_view.dart';

/// Health Connect'ten ya da uygulamadan açılır. Health Connect doğrudan bu
/// ekranı açtığında geri gidilecek sayfa yoktur; "Kapat" ana sayfaya gider
/// (oturum yoksa yönlendirme giriş ekranına götürür).
class HealthConnectPrivacyScreen extends StatelessWidget {
  const HealthConnectPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final canPop = context.canPop();

    return Scaffold(
      appBar: AppBar(
        title: const Text(HealthConnectPrivacy.title),
        automaticallyImplyLeading: canPop,
        leading: canPop
            ? null
            : IconButton(
                tooltip: 'Kapat',
                icon: const Icon(Icons.close_outlined),
                onPressed: () => context.go('/ana-sayfa'),
              ),
      ),
      body: const SafeArea(child: HealthConnectPrivacyView()),
    );
  }
}

import 'package:flutter/material.dart';

class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key, required this.problems});

  final List<String> problems;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yapılandırma eksik',
      home: Scaffold(
        appBar: AppBar(title: const Text('Yapılandırma eksik')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Uygulama başlatılamadı.',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 16),
            ...problems.map(
              (problem) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('• $problem'),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Uygulamayı '
              '`flutter run --dart-define-from-file=.env.local.json` '
              'ile çalıştır.',
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';

/// Giriş, kayıt ve şifre sıfırlama görünümlerinin ortak iskeleti.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    super.key,
    required this.title,
    required this.children,
    this.errorMessage,
    this.infoMessage,
  });

  final String title;
  final List<Widget> children;
  final String? errorMessage;
  final String? infoMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            AppCard(
              color: theme.colorScheme.secondaryContainer,
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const IconBadge(icon: Icons.favorite_border),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Yanıbaşı', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(title, style: theme.textTheme.headlineSmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (infoMessage != null) ...[
              Text(infoMessage!),
              const SizedBox(height: 16),
            ],
            ...children,
            if (errorMessage != null) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: theme.colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        errorMessage!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

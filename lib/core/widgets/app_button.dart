import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

enum AppButtonVariant { primary, secondary, text, tonal, danger }

enum AppButtonSize { regular, small }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.size = AppButtonSize.regular,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;

  /// Metnin solunda, 20 punto.
  final IconData? icon;
  final AppButtonSize size;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? action = isLoading ? null : onPressed;
    final Widget text = Text(label, textAlign: TextAlign.center);
    final Widget child = isLoading
        ? Semantics(
            label: 'Yükleniyor',
            child: const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          )
        : icon == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Flexible(child: text),
            ],
          );
    final small = size == AppButtonSize.small;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(small ? 12 : 16),
    );
    final minimum = small ? const Size(48, 40) : null;
    return switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: action,
        style: small
            ? FilledButton.styleFrom(minimumSize: minimum, shape: shape)
            : null,
        child: child,
      ),
      AppButtonVariant.tonal => FilledButton.tonal(
        onPressed: action,
        style: FilledButton.styleFrom(
          minimumSize: minimum,
          backgroundColor: AppColors.seafoam,
          foregroundColor: AppColors.primaryDark,
          shape: small ? shape : null,
        ),
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: action,
        style: small
            ? OutlinedButton.styleFrom(minimumSize: minimum, shape: shape)
            : null,
        child: child,
      ),
      AppButtonVariant.danger => OutlinedButton(
        onPressed: action,
        style: OutlinedButton.styleFrom(
          minimumSize: minimum,
          foregroundColor: AppColors.error,
          shape: small ? shape : null,
        ),
        child: child,
      ),
      AppButtonVariant.text => TextButton(onPressed: action, child: child),
    };
  }
}

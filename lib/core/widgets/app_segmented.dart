import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

class AppSegment<T> {
  const AppSegment({required this.value, required this.label, this.count});

  final T value;
  final String label;

  /// İsteğe bağlı sayaç ("Senin için 9/14").
  final String? count;
}

/// Bölümlü kontrol (Ölçümler / Belirtiler).
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: Semantics(
                button: true,
                selected: s.value == selected,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onChanged(s.value),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: s.value == selected
                        ? BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.stone),
                          )
                        : null,
                    child: Text(
                      s.count == null ? s.label : '${s.label} ${s.count}',
                      textAlign: TextAlign.center,
                      style: theme.titleSmall?.copyWith(
                        fontWeight: s.value == selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: s.value == selected
                            ? AppColors.deep
                            : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

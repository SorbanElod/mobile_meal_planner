import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';

/// One labeled row of mutually exclusive options (diet / days / meals per
/// day). Generic over the value type so the screen maps enums/ints to labels
/// without duplicating chip layouts (deck p. 113 §01).
class PreferencePicker<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<(T value, String label)> options;
  final ValueChanged<T> onChanged;

  const PreferencePicker({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final (optionValue, optionLabel) in options)
              ChoiceChip(
                label: Text(optionLabel),
                selected: optionValue == value,
                onSelected: (_) => onChanged(optionValue),
                selectedColor: AppColors.primary,
                labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: optionValue == value
                      ? AppColors.onPrimary
                      : AppColors.textPrimary,
                ),
                side: const BorderSide(color: AppColors.border),
                shape: const RoundedRectangleBorder(borderRadius: AppRadius.full),
              ),
          ],
        ),
      ],
    );
  }
}

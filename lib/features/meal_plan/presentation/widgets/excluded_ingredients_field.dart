import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';

/// Free-text input that accumulates excluded ingredients as removable chips
/// (deck p. 113 §01: "kizárt hozzávalók megadása"). Local widget state only —
/// the list itself is owned by the parent screen.
class ExcludedIngredientsField extends StatefulWidget {
  final List<String> excluded;
  final ValueChanged<List<String>> onChanged;

  const ExcludedIngredientsField({
    super.key,
    required this.excluded,
    required this.onChanged,
  });

  @override
  State<ExcludedIngredientsField> createState() => _ExcludedIngredientsFieldState();
}

class _ExcludedIngredientsFieldState extends State<ExcludedIngredientsField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add(String raw) {
    final value = raw.trim().toLowerCase();
    if (value.isEmpty) return;
    if (widget.excluded.contains(value)) {
      _controller.clear();
      return;
    }
    widget.onChanged([...widget.excluded, value]);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Excluded ingredients', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: 'e.g. mushroom, peanut… (press Enter to add)',
            border: OutlineInputBorder(
              borderRadius: AppRadius.md,
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.md,
              borderSide: const BorderSide(color: AppColors.border),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
          ),
          textInputAction: TextInputAction.done,
          onSubmitted: _add,
        ),
        if (widget.excluded.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final ingredient in widget.excluded)
                Chip(
                  label: Text(ingredient),
                  onDeleted: () =>
                      widget.onChanged(widget.excluded.where((i) => i != ingredient).toList()),
                  deleteIconColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.border),
                  shape: const RoundedRectangleBorder(borderRadius: AppRadius.full),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

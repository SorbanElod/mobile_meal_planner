import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/primary_button.dart';
import '../models/meal_plan_preferences.dart';
import '../providers/meal_plan_provider.dart';
import 'widgets/excluded_ingredients_field.dart';
import 'widgets/meal_plan_result.dart';
import 'widgets/preference_picker.dart';

/// Meal Plan Generator tab (deck p. 113 §01): the user picks diet, days,
/// meals per day and excluded ingredients, then taps Generate. The form
/// fields are local widget state; the generated plan lives in
/// [mealPlanProvider] — the screen only renders that state and forwards
/// actions (deck p. 114 §04).
class MealPlanGeneratorScreen extends ConsumerStatefulWidget {
  const MealPlanGeneratorScreen({super.key});

  @override
  ConsumerState<MealPlanGeneratorScreen> createState() =>
      _MealPlanGeneratorScreenState();
}

class _MealPlanGeneratorScreenState
    extends ConsumerState<MealPlanGeneratorScreen> {
  DietType _diet = DietType.regular;
  int _days = 3;
  int _mealsPerDay = 3;
  List<String> _excluded = const [];

  MealPlanPreferences get _prefs => MealPlanPreferences(
    diet: _diet,
    days: _days,
    mealsPerDay: _mealsPerDay,
    excludedIngredients: _excluded,
  );

  /// Any form change invalidates a previously shown plan (it no longer
  /// matches the form) — back to idle.
  void _onFormChanged(void Function() update) {
    setState(update);
    ref.read(mealPlanProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mealPlanProvider);
    final isLoading = state is MealPlanLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Meal Plan Generator', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: ListView(
            physics: const ClampingScrollPhysics(),
            children: [
              PreferencePicker<DietType>(
                label: 'Diet',
                value: _diet,
                options: const [
                  (DietType.regular, 'Regular'),
                  (DietType.vegetarian, 'Vegetarian'),
                  (DietType.vegan, 'Vegan'),
                ],
                onChanged: (v) => _onFormChanged(() => _diet = v),
              ),
              const SizedBox(height: AppSpacing.md),
              PreferencePicker<int>(
                label: 'Days',
                value: _days,
                options: const [(1, '1'), (3, '3'), (7, '7')],
                onChanged: (v) => _onFormChanged(() => _days = v),
              ),
              const SizedBox(height: AppSpacing.md),
              PreferencePicker<int>(
                label: 'Meals per day',
                value: _mealsPerDay,
                options: const [(2, '2'), (3, '3')],
                onChanged: (v) => _onFormChanged(() => _mealsPerDay = v),
              ),
              const SizedBox(height: AppSpacing.md),
              ExcludedIngredientsField(
                excluded: _excluded,
                onChanged: (v) => _onFormChanged(() => _excluded = v),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: isLoading ? 'Generating…' : 'Generate Meal Plan',
                // Disabled while loading (deck p. 52): no double-tap requests.
                onPressed: isLoading
                    ? null
                    : () => ref.read(mealPlanProvider.notifier).generate(_prefs),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildStateArea(state),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ],
    );
  }

  /// Renders the non-form part of the screen for the current provider state.
  /// Success content (day/meal breakdown) lands in the next feature.
  Widget _buildStateArea(MealPlanState state) {
    switch (state) {
      case MealPlanIdle():
        return Text(
          'Pick your preferences and tap Generate.',
          style: Theme.of(context).textTheme.bodySmall,
        );
      case MealPlanLoading():
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: CircularProgressIndicator(),
          ),
        );
      case MealPlanError(:final userMessage):
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.accentAmber.withValues(alpha: 0.25),
            borderRadius: AppRadius.md,
          ),
          child: Column(
            children: [
              Text(userMessage, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              ElevatedButton(
                onPressed: () =>
                    ref.read(mealPlanProvider.notifier).generate(_prefs),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      case MealPlanSuccess(:final plan):
        return MealPlanResult(plan: plan);
    }
  }
}

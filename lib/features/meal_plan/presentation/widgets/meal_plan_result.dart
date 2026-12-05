import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../models/meal_plan.dart';
import '../../models/meal_plan_day.dart';
import '../../models/planned_meal.dart';

/// The generated plan, broken down by day and meal (deck p. 114 §05).
/// Purely presentational: the [MealPlan] arrives via constructor and has
/// already passed validation in the repository layer.
class MealPlanResult extends StatelessWidget {
  final MealPlan plan;

  const MealPlanResult({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your meal plan', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        for (final day in plan.days)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _DayCard(day: day),
          ),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  final MealPlanDay day;

  const _DayCard({required this.day});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Day ${day.day}', style: Theme.of(context).textTheme.titleMedium),
                Text(
                  '${day.totalCalories} kcal',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final meal in day.meals) _MealRow(meal: meal),
          ],
        ),
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  final PlannedMeal meal;

  const _MealRow({required this.meal});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(_iconFor(meal.type), size: 20, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              meal.name,
              style: Theme.of(context).textTheme.bodyMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text('${meal.calories} kcal', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  IconData _iconFor(MealType type) => switch (type) {
    MealType.breakfast => Icons.wb_twilight,
    MealType.lunch => Icons.wb_sunny,
    MealType.dinner => Icons.nightlight_round,
    MealType.snack => Icons.cookie_outlined,
  };
}

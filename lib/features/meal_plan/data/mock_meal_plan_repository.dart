import '../../../core/errors/app_exception.dart';
import '../models/meal_plan.dart';
import '../models/meal_plan_preferences.dart';
import 'meal_plan_repository.dart';
import 'mock_ai_meal_plan_service.dart';

/// The production repository for now: delegates generation to the
/// [MockAiMealPlanService] and applies the validation pipeline from
/// deck p. 72 — structural (thrown as FormatException during parsing)
/// then business (preferences match) — so an invalid plan never reaches
/// the UI as if it were valid.
class MockMealPlanRepository implements MealPlanRepository {
  final MockAiMealPlanService _service;

  const MockMealPlanRepository(this._service);

  @override
  Future<MealPlan> generateMealPlan(MealPlanPreferences prefs) async {
    try {
      final plan = await _service.generate(prefs);
      final problems = plan.validate(prefs);
      if (problems.isNotEmpty) {
        throw ValidationException(
          'The generated plan did not meet the requirements: '
          '${problems.join(' ')}',
        );
      }
      return plan;
    } on FormatException {
      throw AppException.parse();
    }
  }
}

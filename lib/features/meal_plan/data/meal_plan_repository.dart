import '../models/meal_plan.dart';
import '../models/meal_plan_preferences.dart';

/// Single data-access point for meal plan generation (same role as
/// [RecipeRepository] for recipes). The UI/providers only see this
/// interface, so the source — Mock AI Service now, own backend + real AI
/// later (deck p. 113 §03) — can change without touching presentation code.
abstract class MealPlanRepository {
  /// Generates a plan matching [prefs]. Throws [AppException] when the
  /// generation fails or the result fails validation (deck p. 70–72).
  Future<MealPlan> generateMealPlan(MealPlanPreferences prefs);
}

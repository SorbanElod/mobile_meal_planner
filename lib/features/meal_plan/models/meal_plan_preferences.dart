/// The user's input for one meal plan generation (deck p. 113 §01):
/// diet, number of days, meals per day and excluded ingredients.
/// Plain immutable data — the screen collects it, the mock service and the
/// validator both consume it.
class MealPlanPreferences {
  final DietType diet;
  final int days;
  final int mealsPerDay;
  final List<String> excludedIngredients;

  const MealPlanPreferences({
    required this.diet,
    required this.days,
    required this.mealsPerDay,
    this.excludedIngredients = const [],
  });

  /// Serialized form sent to a (real) backend, mirroring deck p. 48:
  /// { "diet": "vegetarian", "days": 3, "meals_per_day": 3,
  ///   "excluded_ingredients": ["mushrooms"] }
  Map<String, dynamic> toJson() => {
    'diet': diet.name,
    'days': days,
    'meals_per_day': mealsPerDay,
    'excluded_ingredients': excludedIngredients,
  };
}

enum DietType { regular, vegetarian, vegan }

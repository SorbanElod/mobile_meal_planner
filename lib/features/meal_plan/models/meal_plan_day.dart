import 'planned_meal.dart';

/// One day of a generated plan (deck p. 66):
/// { "day": 1, "meals": [ {…}, {…}, {…} ] }
class MealPlanDay {
  final int day;
  final List<PlannedMeal> meals;

  const MealPlanDay({required this.day, required this.meals});

  factory MealPlanDay.fromJson(Map<String, dynamic> json) {
    final day = json['day'];
    final mealsJson = json['meals'];
    if (day is! num) {
      throw const FormatException('Meal plan day is missing a numeric "day"');
    }
    if (mealsJson is! List) {
      throw const FormatException('Meal plan day is missing a "meals" array');
    }
    return MealPlanDay(
      day: day.toInt(),
      meals: mealsJson
          .map((m) => PlannedMeal.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'day': day,
    'meals': meals.map((m) => m.toJson()).toList(),
  };

  /// Total calories of the day — used by the result screen's summary.
  int get totalCalories =>
      meals.fold(0, (sum, meal) => sum + meal.calories);
}

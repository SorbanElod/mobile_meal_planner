import 'meal_plan_day.dart';
import 'meal_plan_preferences.dart';

/// A generated meal plan (deck p. 66): { "days": [ {…}, {…}, {…} ] }
/// Parsed from the AI/backend JSON into typed models, then validated against
/// the preferences the user asked for (deck p. 67–72).
class MealPlan {
  final List<MealPlanDay> days;

  const MealPlan({required this.days});

  factory MealPlan.fromJson(Map<String, dynamic> json) {
    final daysJson = json['days'];
    if (daysJson is! List) {
      throw const FormatException('Meal plan is missing a "days" array');
    }
    return MealPlan(
      days: daysJson
          .map((d) => MealPlanDay.fromJson(d as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'days': days.map((d) => d.toJson()).toList(),
  };

  /// Business validation (deck p. 68): the JSON can be structurally perfect
  /// and still not match what the user asked for. Returns the list of
  /// problems found — empty means the plan is acceptable to display.
  ///
  /// Checks (deck p. 88: days count, meals per day) plus dietary rules:
  /// excluded ingredients must not appear in any meal name, and vegetarian/
  /// vegan plans must not contain meat/fish/dairy keywords.
  List<String> validate(MealPlanPreferences prefs) {
    final problems = <String>[];

    if (days.length != prefs.days) {
      problems.add('Expected ${prefs.days} day(s), got ${days.length}.');
    }
    for (final day in days) {
      if (day.meals.length != prefs.mealsPerDay) {
        problems.add(
          'Day ${day.day} has ${day.meals.length} meal(s), expected ${prefs.mealsPerDay}.',
        );
      }
    }

    final forbidden = <String>[
      ...prefs.excludedIngredients.map((i) => i.toLowerCase()),
      if (prefs.diet != DietType.regular) ..._meatKeywords,
      if (prefs.diet == DietType.vegan) ..._dairyKeywords,
    ];
    if (forbidden.isNotEmpty) {
      for (final day in days) {
        for (final meal in day.meals) {
          final name = meal.name.toLowerCase();
          for (final word in forbidden) {
            if (word.isNotEmpty && name.contains(word)) {
              problems.add(
                '"${meal.name}" contains forbidden ingredient "$word".',
              );
            }
          }
        }
      }
    }

    return problems;
  }

  static const _meatKeywords = [
    'chicken', 'beef', 'pork', 'bacon', 'ham', 'sausage', 'turkey',
    'fish', 'salmon', 'tuna', 'shrimp', 'meat',
  ];

  static const _dairyKeywords = [
    'cheese', 'milk', 'butter', 'cream', 'yogurt', 'egg',
  ];
}

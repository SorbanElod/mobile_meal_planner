import 'dart:convert';

import '../models/meal_plan.dart';
import '../models/meal_plan_day.dart';
import '../models/meal_plan_preferences.dart';
import '../models/planned_meal.dart';

/// The stand-in for a real AI backend (deck p. 113 §03, p. 117: the mock must
/// respect the given preferences, not return the same canned plan every time).
///
/// It picks from curated meal templates filtered by diet and excluded
/// ingredients. Selection is deterministic per (preferences, call count):
/// the same preferences always give the same first plan — which keeps tests
/// and demos reproducible — while repeated generations in one session rotate
/// through different combinations.
class MockAiMealPlanService {
  int _callCount = 0;

  /// Simulates AI latency (deck p. 51): the caller sees a real Loading state.
  Future<MealPlan> generate(MealPlanPreferences prefs) async {
    final seed = _seed(prefs, _callCount++);
    await Future<void>.delayed(Duration(milliseconds: 1500 + seed % 1000));
    return _buildPlan(prefs, seed);
  }

  MealPlan _buildPlan(MealPlanPreferences prefs, int seed) {
    final days = <MealPlanDay>[];
    for (var d = 0; d < prefs.days; d++) {
      final meals = <PlannedMeal>[];
      final slots = _mealSlots(prefs.mealsPerDay);
      for (var m = 0; m < slots.length; m++) {
        final pool = _poolFor(slots[m], prefs);
        // Spread picks across the pool using the seed; day/meal offsets are
        // coprime with the pool size (7), so days within one plan differ.
        final template = pool[(seed + d * 3 + m * 5) % pool.length];
        meals.add(
          PlannedMeal(
            type: slots[m],
            name: template.name,
            calories: template.calories,
          ),
        );
      }
      days.add(MealPlanDay(day: d + 1, meals: meals));
    }
    return MealPlan(days: days);
  }

  /// Meal types for the requested meals-per-day: 2 → breakfast + lunch,
  /// 3 → breakfast + lunch + dinner (deck p. 113 §01).
  List<MealType> _mealSlots(int mealsPerDay) => mealsPerDay == 2
      ? const [MealType.breakfast, MealType.lunch]
      : const [MealType.breakfast, MealType.lunch, MealType.dinner];

  List<_MealTemplate> _poolFor(MealType type, MealPlanPreferences prefs) {
    final pool = _templates.where((t) => t.type == type).toList();
    return pool.where((t) => _allowed(t, prefs)).toList();
  }

  /// Dietary + exclusion filter (deck p. 117: the mock must honor the prefs).
  bool _allowed(_MealTemplate t, MealPlanPreferences prefs) {
    if (prefs.diet == DietType.vegan && !t.vegan) return false;
    if (prefs.diet == DietType.vegetarian && !t.vegetarian) return false;
    final name = t.name.toLowerCase();
    for (final excluded in prefs.excludedIngredients) {
      final word = excluded.trim().toLowerCase();
      if (word.isNotEmpty && (name.contains(word) || t.ingredients.any((i) => i.contains(word)))) {
        return false;
      }
    }
    return true;
  }

  /// Stable hash of the preferences + call index → deterministic picks.
  int _seed(MealPlanPreferences prefs, int call) {
    final payload = jsonEncode([prefs.toJson(), call]);
    return payload.hashCode;
  }

  static const _templates = [
    // Breakfast
    _MealTemplate(MealType.breakfast, 'Oatmeal with berries', 350, vegetarian: true, vegan: true, ingredients: ['oats', 'berries', 'almond milk']),
    _MealTemplate(MealType.breakfast, 'Avocado toast', 390, vegetarian: true, vegan: true, ingredients: ['bread', 'avocado', 'olive oil']),
    _MealTemplate(MealType.breakfast, 'Smoothie bowl', 300, vegetarian: true, vegan: true, ingredients: ['banana', 'spinach', 'almond milk']),
    _MealTemplate(MealType.breakfast, 'Scrambled eggs on toast', 320, vegetarian: true, vegan: false, ingredients: ['eggs', 'bread', 'butter']),
    _MealTemplate(MealType.breakfast, 'Greek yogurt with honey', 280, vegetarian: true, vegan: false, ingredients: ['yogurt', 'honey']),
    _MealTemplate(MealType.breakfast, 'Pancakes with maple syrup', 450, vegetarian: true, vegan: false, ingredients: ['flour', 'eggs', 'milk', 'syrup']),
    _MealTemplate(MealType.breakfast, 'Cheese omelette', 380, vegetarian: true, vegan: false, ingredients: ['eggs', 'cheese']),
    // Lunch
    _MealTemplate(MealType.lunch, 'Vegetable soup', 250, vegetarian: true, vegan: true, ingredients: ['carrot', 'celery', 'tomato']),
    _MealTemplate(MealType.lunch, 'Buddha bowl with chickpeas', 520, vegetarian: true, vegan: true, ingredients: ['chickpeas', 'quinoa', 'avocado']),
    _MealTemplate(MealType.lunch, 'Quinoa salad', 480, vegetarian: true, vegan: true, ingredients: ['quinoa', 'cucumber', 'olive oil']),
    _MealTemplate(MealType.lunch, 'Caprese sandwich', 480, vegetarian: true, vegan: false, ingredients: ['bread', 'mozzarella cheese', 'tomato']),
    _MealTemplate(MealType.lunch, 'Mushroom risotto', 550, vegetarian: true, vegan: false, ingredients: ['rice', 'mushroom', 'parmesan cheese']),
    _MealTemplate(MealType.lunch, 'Grilled chicken salad', 450, vegetarian: false, vegan: false, ingredients: ['chicken', 'lettuce', 'olive oil']),
    _MealTemplate(MealType.lunch, 'Tuna wrap', 430, vegetarian: false, vegan: false, ingredients: ['tuna', 'tortilla', 'mayonnaise']),
    // Dinner
    _MealTemplate(MealType.dinner, 'Vegetarian pasta', 580, vegetarian: true, vegan: true, ingredients: ['pasta', 'tomato', 'basil']),
    _MealTemplate(MealType.dinner, 'Lentil curry', 510, vegetarian: true, vegan: true, ingredients: ['lentils', 'coconut milk', 'curry']),
    _MealTemplate(MealType.dinner, 'Tofu stir-fry', 490, vegetarian: true, vegan: true, ingredients: ['tofu', 'broccoli', 'soy sauce']),
    _MealTemplate(MealType.dinner, 'Cheese pizza', 650, vegetarian: true, vegan: false, ingredients: ['pizza dough', 'mozzarella cheese', 'tomato']),
    _MealTemplate(MealType.dinner, 'Mushroom omelette', 320, vegetarian: true, vegan: false, ingredients: ['eggs', 'mushroom', 'cheese']),
    _MealTemplate(MealType.dinner, 'Beef stir-fry', 620, vegetarian: false, vegan: false, ingredients: ['beef', 'peppers', 'soy sauce']),
    _MealTemplate(MealType.dinner, 'Salmon with vegetables', 540, vegetarian: false, vegan: false, ingredients: ['salmon', 'asparagus', 'lemon']),
  ];
}

class _MealTemplate {
  final MealType type;
  final String name;
  final int calories;
  final bool vegetarian;
  final bool vegan;
  final List<String> ingredients;

  const _MealTemplate(
    this.type,
    this.name,
    this.calories, {
    required this.vegetarian,
    required this.vegan,
    required this.ingredients,
  });
}

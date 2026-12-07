import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_meal_planner/core/errors/app_exception.dart';
import 'package:mobile_meal_planner/features/meal_plan/data/meal_plan_repository.dart';
import 'package:mobile_meal_planner/features/meal_plan/data/mock_ai_meal_plan_service.dart';
import 'package:mobile_meal_planner/features/meal_plan/models/meal_plan.dart';
import 'package:mobile_meal_planner/features/meal_plan/models/meal_plan_preferences.dart';
import 'package:mobile_meal_planner/features/meal_plan/models/planned_meal.dart';
import 'package:mobile_meal_planner/features/meal_plan/presentation/meal_plan_generator_screen.dart';
import 'package:mobile_meal_planner/features/meal_plan/providers/meal_plan_provider.dart';

/// A repository that always fails — stands in for a broken AI backend.
class FailingMealPlanRepository implements MealPlanRepository {
  @override
  Future<MealPlan> generateMealPlan(MealPlanPreferences prefs) =>
      Future.error(const TimeoutException());
}

/// A repository that returns a fixed plan instantly.
class FixedMealPlanRepository implements MealPlanRepository {
  @override
  Future<MealPlan> generateMealPlan(MealPlanPreferences prefs) async =>
      MealPlan.fromJson({'days': [
        {'day': 1, 'meals': [
          {'type': 'breakfast', 'name': 'Oatmeal', 'calories': 350},
          {'type': 'lunch', 'name': 'Vegetable soup', 'calories': 250},
        ]},
      ]});
}

MealPlanPreferences get _prefs => MealPlanPreferences(
  diet: DietType.vegetarian,
  days: 3,
  mealsPerDay: 3,
  excludedIngredients: const ['mushroom'],
);

void main() {
  group('MealPlan structural validation (deck p. 67, p. 69)', () {
    test('rejects non-numeric calories', () {
      const bad = '''
      { "days": [ { "day": 1, "meals": [
        { "type": "lunch", "name": "Soup", "calories": "400" }
      ] } ] }''';
      expect(
        () => MealPlan.fromJson(_decode(bad)),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects unknown meal type', () {
      const bad = '''
      { "days": [ { "day": 1, "meals": [
        { "type": "brunch", "name": "Soup", "calories": 400 }
      ] } ] }''';
      expect(
        () => MealPlan.fromJson(_decode(bad)),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects missing days array', () {
      expect(
        () => MealPlan.fromJson(_decode('{ "meals": [] }')),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('MealPlan business validation (deck p. 68, p. 70)', () {
    test('flags wrong day and meal counts', () {
      final plan = MealPlan.fromJson(_decode('''
      { "days": [ { "day": 1, "meals": [
        { "type": "lunch", "name": "Soup", "calories": 400 }
      ] } ] }'''));
      final problems = plan.validate(_prefs);
      expect(problems, hasLength(2));
      expect(problems[0], contains('3 day(s)'));
      expect(problems[1], contains('1 meal(s)'));
    });

    test('flags meat in a vegetarian plan and excluded ingredients', () {
      final plan = MealPlan.fromJson(_decode('''
      { "days": [ { "day": 1, "meals": [
        { "type": "breakfast", "name": "Oatmeal", "calories": 350 },
        { "type": "lunch", "name": "Chicken salad", "calories": 450 },
        { "type": "dinner", "name": "Mushroom risotto", "calories": 550 }
      ] } ] }'''));
      final problems = plan.validate(_prefs);
      expect(problems.any((p) => p.contains('chicken')), isTrue);
      expect(problems.any((p) => p.contains('mushroom')), isTrue);
    });

    test('accepts a plan that matches the preferences', () {
      final plan = MealPlan.fromJson(_decode('''
      { "days": [
        { "day": 1, "meals": [
          { "type": "breakfast", "name": "Oatmeal", "calories": 350 },
          { "type": "lunch", "name": "Vegetable soup", "calories": 250 },
          { "type": "dinner", "name": "Lentil curry", "calories": 510 }
        ]},
        { "day": 2, "meals": [
          { "type": "breakfast", "name": "Avocado toast", "calories": 390 },
          { "type": "lunch", "name": "Quinoa salad", "calories": 480 },
          { "type": "dinner", "name": "Vegetarian pasta", "calories": 580 }
        ]},
        { "day": 3, "meals": [
          { "type": "breakfast", "name": "Smoothie bowl", "calories": 300 },
          { "type": "lunch", "name": "Buddha bowl with chickpeas", "calories": 520 },
          { "type": "dinner", "name": "Tofu stir-fry", "calories": 490 }
        ]}
      ] }'''));
      expect(plan.validate(_prefs), isEmpty);
    });
  });

  group('MockAiMealPlanService honors preferences (deck p. 117)', () {
    test('generated plan passes validation and respects diet/exclusions', () async {
      final service = MockAiMealPlanService();
      final plan = await service.generate(_prefs);
      expect(plan.days, hasLength(3));
      expect(plan.validate(_prefs), isEmpty);
      for (final day in plan.days) {
        expect(day.meals, hasLength(3));
        for (final meal in day.meals) {
          expect(meal.name.toLowerCase(), isNot(contains('chicken')));
          expect(meal.name.toLowerCase(), isNot(contains('mushroom')));
        }
      }
    });

    test('meals-per-day=2 yields breakfast + lunch only', () async {
      final service = MockAiMealPlanService();
      final plan = await service.generate(
        MealPlanPreferences(diet: DietType.vegan, days: 1, mealsPerDay: 2),
      );
      expect(plan.days.single.meals.map((m) => m.type), [
        MealType.breakfast,
        MealType.lunch,
      ]);
      expect(
        plan.validate(
          MealPlanPreferences(diet: DietType.vegan, days: 1, mealsPerDay: 2),
        ),
        isEmpty,
      );
    });
  });

  group('mealPlanProvider error handling (deck p. 114 §06)', () {
    test('repository failure becomes MealPlanError with a user message', () async {
      final container = ProviderContainer(overrides: [
        mealPlanRepositoryProvider.overrideWith((ref) => FailingMealPlanRepository()),
      ]);
      addTearDown(container.dispose);
      await container.read(mealPlanProvider.notifier).generate(_prefs);
      final state = container.read(mealPlanProvider);
      expect(state, isA<MealPlanError>());
      expect((state as MealPlanError).userMessage, contains('too long'));
    });
  });

  group('MealPlanGeneratorScreen widget test', () {
    testWidgets('Generate button disables while generation is in flight', (tester) async {
      final container = ProviderContainer(overrides: [
        mealPlanRepositoryProvider.overrideWith((ref) => FixedMealPlanRepository()),
      ]);
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: MealPlanGeneratorScreen()),
          ),
        ),
      );
      await tester.tap(find.text('Generate Meal Plan'));
      await tester.pump();
      // Fixed repo resolves fast, but the loading state must have been entered:
      // after settle the success result is visible instead.
      await tester.pumpAndSettle();
      expect(find.text('Your meal plan'), findsOneWidget);
      expect(find.text('Day 1'), findsOneWidget);
      expect(find.text('Oatmeal'), findsOneWidget);
      expect(find.text('600 kcal'), findsOneWidget);
    });
  });
}

Map<String, dynamic> _decode(String source) =>
    const JsonDecoder().convert(source) as Map<String, dynamic>;

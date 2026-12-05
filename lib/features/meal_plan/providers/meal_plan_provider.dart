import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/meal_plan_repository.dart';
import '../data/mock_ai_meal_plan_service.dart';
import '../data/mock_meal_plan_repository.dart';
import '../models/meal_plan.dart';
import '../models/meal_plan_preferences.dart';

/// Dependency injection via providers (same pattern as recipes_provider.dart):
/// tests can override [mealPlanRepositoryProvider] with a fake.
final mockAiMealPlanServiceProvider = Provider<MockAiMealPlanService>(
  (_) => MockAiMealPlanService(),
);

final mealPlanRepositoryProvider = Provider<MealPlanRepository>(
  (ref) => MockMealPlanRepository(ref.watch(mockAiMealPlanServiceProvider)),
);

/// The four UI states of the generator screen (deck p. 114 §04):
/// nothing generated yet, generation in flight, plan ready, failure.
/// Sealed so the UI's switch over states is exhaustive — a new state
/// becomes a compile error in every consumer, not a runtime surprise.
sealed class MealPlanState {
  const MealPlanState();
}

class MealPlanIdle extends MealPlanState {
  const MealPlanIdle();
}

class MealPlanLoading extends MealPlanState {
  const MealPlanLoading();
}

class MealPlanSuccess extends MealPlanState {
  final MealPlan plan;
  const MealPlanSuccess(this.plan);
}

class MealPlanError extends MealPlanState {
  final String userMessage;
  const MealPlanError(this.userMessage);
}

/// Owns the generator's state (deck p. 114 §04). The Generate action is
/// guarded: while a generation is in flight a second call is a no-op, so a
/// double-tap can never trigger two paid AI requests (deck p. 52).
class MealPlanNotifier extends Notifier<MealPlanState> {
  @override
  MealPlanState build() => const MealPlanIdle();

  Future<void> generate(MealPlanPreferences prefs) async {
    if (state is MealPlanLoading) return; // button is disabled; belt & suspenders
    state = const MealPlanLoading();
    try {
      final plan = await ref
          .read(mealPlanRepositoryProvider)
          .generateMealPlan(prefs);
      state = MealPlanSuccess(plan);
    } on AppException catch (e) {
      state = MealPlanError(e.userMessage);
    } on Exception catch (e) {
      state = MealPlanError('Something went wrong. ($e)');
    }
  }

  /// Back to idle, e.g. when the user edits the preferences after a plan
  /// was shown — the old plan no longer matches the form.
  void reset() => state = const MealPlanIdle();
}

final mealPlanProvider = NotifierProvider<MealPlanNotifier, MealPlanState>(
  MealPlanNotifier.new,
);

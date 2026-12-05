/// One meal inside a generated day (deck p. 66 JSON schema):
/// { "type": "breakfast", "name": "Zabkása", "calories": 350 }
class PlannedMeal {
  final MealType type;
  final String name;
  final int calories;

  const PlannedMeal({
    required this.type,
    required this.name,
    required this.calories,
  });

  factory PlannedMeal.fromJson(Map<String, dynamic> json) {
    final type = mealTypeFromString(json['type']);
    final name = json['name'];
    final calories = json['calories'];
    // Structural validation (deck p. 67): a meal without a known type, a
    // name or a numeric calorie count does not match the schema → reject.
    if (type == null || name is! String || name.trim().isEmpty) {
      throw const FormatException('Planned meal is missing type/name');
    }
    if (calories is! num) {
      throw const FormatException('Planned meal calories must be a number');
    }
    return PlannedMeal(
      type: type,
      name: name.trim(),
      calories: calories.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'name': name,
    'calories': calories,
  };
}

enum MealType { breakfast, lunch, dinner, snack }

/// Parses the JSON string back into the enum; unknown values → null
/// (the caller treats that as a schema violation, deck p. 67).
MealType? mealTypeFromString(dynamic value) {
  if (value is! String) return null;
  for (final type in MealType.values) {
    if (type.name == value) return type;
  }
  return null;
}

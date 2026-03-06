class MacroBreakdown {
  final int protein;
  final int carbs;
  final int fats;

  MacroBreakdown({
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  factory MacroBreakdown.fromJson(Map<String, dynamic> json) {
    return MacroBreakdown(
      protein: json['protein'] ?? 0,
      carbs: json['carbs'] ?? 0,
      fats: json['fats'] ?? 0,
    );
  }
}

class MealItem {
  final String name;
  final String type;
  final int calories;
  final int protein;
  final String description;

  MealItem({
    required this.name,
    required this.type,
    required this.calories,
    required this.protein,
    required this.description,
  });

  factory MealItem.fromJson(Map<String, dynamic> json) {
    return MealItem(
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      calories: json['calories'] ?? 0,
      protein: json['protein'] ?? 0,
      description: json['description'] ?? '',
    );
  }
}

class DietPlan {
  final String? id;
  final String? createdAt;
  final String planName;
  final int totalCalories;
  final MacroBreakdown macros;
  final List<MealItem> meals;

  DietPlan({
    this.id,
    this.createdAt,
    required this.planName,
    required this.totalCalories,
    required this.macros,
    required this.meals,
  });

  factory DietPlan.fromJson(Map<String, dynamic> json) {
    return DietPlan(
      id: json['id'],
      createdAt: json['created_at'],
      planName: json['plan_name'] ?? '',
      totalCalories: json['total_calories'] ?? 0,
      macros: MacroBreakdown.fromJson(json['macros'] ?? {}),
      meals: (json['meals'] as List? ?? [])
          .map((meal) => MealItem.fromJson(meal))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'plan_name': planName,
      'total_calories': totalCalories,
      'macros': {
        'protein': macros.protein,
        'carbs': macros.carbs,
        'fats': macros.fats,
      },
      'meals': meals
          .map(
            (m) => {
              'name': m.name,
              'type': m.type,
              'calories': m.calories,
              'protein': m.protein,
              'description': m.description,
            },
          )
          .toList(),
    };
  }
}

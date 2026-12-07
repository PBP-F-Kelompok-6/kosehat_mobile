class MealPlan {
  const MealPlan({
    this.id,
    required this.date,
    required this.mealType,
    required this.name,
    required this.estimatedCost,
    this.calories,
    required this.isHomemade,
    required this.packagingUsed,
    required this.notes,
  });
  final int? id;
  final DateTime date;
  final String mealType, name, notes;
  final int estimatedCost, packagingUsed;
  final int? calories;
  final bool isHomemade;

  factory MealPlan.fromJson(Map<String, dynamic> json) {
    int number(dynamic value) =>
        value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;
    final rawDate = json['date']?.toString();
    final homemade = json['is_homemade'];
    return MealPlan(
      id: json['id'] == null ? null : number(json['id']),
      date: DateTime.tryParse(rawDate ?? '') ?? DateTime.now(),
      mealType: json['meal_type']?.toString() ?? 'sarapan',
      name: json['name']?.toString() ?? '',
      estimatedCost: number(json['estimated_cost']),
      calories: json['calories'] == null ? null : number(json['calories']),
      isHomemade:
          homemade == true ||
          homemade?.toString().toLowerCase() == 'true' ||
          homemade?.toString() == '1',
      packagingUsed: number(json['packaging_used']),
      notes: json['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'date':
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
    'meal_type': mealType,
    'name': name,
    'estimated_cost': estimatedCost,
    'calories': calories,
    'is_homemade': isHomemade,
    'packaging_used': packagingUsed,
    'notes': notes,
  };
}

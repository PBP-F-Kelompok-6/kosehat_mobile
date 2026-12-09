class RecipeIngredient {
  final String name;
  final double? amount;
  final String unit;

  const RecipeIngredient({
    required this.name,
    required this.amount,
    required this.unit,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      name: json['name']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble(),
      unit: json['unit']?.toString() ?? '',
    );
  }
}

class RecipeInstruction {
  final int number;
  final String step;

  const RecipeInstruction({required this.number, required this.step});

  factory RecipeInstruction.fromJson(Map<String, dynamic> json) {
    return RecipeInstruction(
      number: (json['number'] as num?)?.toInt() ?? 0,
      step: json['step']?.toString() ?? '',
    );
  }
}

class Recipe {
  final int id;
  final String title;
  final String description;
  final String? imageUrl;
  final int prepTimeMinutes;
  final String estimatedCostFormatted;
  final int proteinGrams;
  final String tag;
  final List<RecipeIngredient> ingredients;
  final List<String> equipments;
  final List<RecipeInstruction> instructions;

  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.prepTimeMinutes,
    required this.estimatedCostFormatted,
    required this.proteinGrams,
    required this.tag,
    this.ingredients = const [],
    this.equipments = const [],
    this.instructions = const [],
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: (json['id'] as num).toInt(),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imageUrl: json['image_url'] as String?,
      prepTimeMinutes: (json['prep_time_minutes'] as num?)?.toInt() ?? 0,
      estimatedCostFormatted:
          json['estimated_cost_formatted']?.toString() ?? '',
      proteinGrams: (json['protein_grams'] as num?)?.toInt() ?? 0,
      tag: json['tag']?.toString() ?? '',
      ingredients: (json['ingredients'] as List<dynamic>? ?? [])
          .map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
          .toList(),
      equipments: (json['equipments'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      instructions: (json['instructions'] as List<dynamic>? ?? [])
          .map((e) => RecipeInstruction.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class RecipePage {
  final List<Recipe> recipes;
  final int currentPage;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;
  final int totalCount;

  const RecipePage({
    required this.recipes,
    required this.currentPage,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
    required this.totalCount,
  });

  factory RecipePage.fromJson(Map<String, dynamic> json) {
    final pagination = json['pagination'] as Map<String, dynamic>? ?? {};
    return RecipePage(
      recipes: (json['recipes'] as List<dynamic>? ?? [])
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentPage: (pagination['current_page'] as num?)?.toInt() ?? 1,
      totalPages: (pagination['total_pages'] as num?)?.toInt() ?? 1,
      hasNext: pagination['has_next'] as bool? ?? false,
      hasPrevious: pagination['has_previous'] as bool? ?? false,
      totalCount: (pagination['total_count'] as num?)?.toInt() ?? 0,
    );
  }
}

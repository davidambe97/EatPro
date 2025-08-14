class Meal {
  final String id;
  final String name;
  final int calories;
  final int protein;
  final int prepTime;
  final List<String> tags;
  final String emoji;
  final double rating;
  final List<String> ingredients;
  
  Meal({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.prepTime,
    required this.tags,
    required this.emoji,
    required this.rating,
    required this.ingredients,
  });

  Meal copyWith({
    String? id,
    String? name,
    int? calories,
    int? protein,
    int? prepTime,
    List<String>? tags,
    String? emoji,
    double? rating,
    List<String>? ingredients,
  }) {
    return Meal(
      id: id ?? this.id,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      prepTime: prepTime ?? this.prepTime,
      tags: tags ?? this.tags,
      emoji: emoji ?? this.emoji,
      rating: rating ?? this.rating,
      ingredients: ingredients ?? this.ingredients,
    );
  }
}

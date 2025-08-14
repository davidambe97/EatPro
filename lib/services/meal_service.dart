import '../models/meal.dart';
import '../models/shopping_item.dart';

class MealService {
  // Generate shopping list from selected meals
  static List<ShoppingItem> generateShoppingList(List<Meal> meals) {
    Map<String, List<String>> categorizedIngredients = {};
    
    // Collect all ingredients from meals
    for (Meal meal in meals) {
      for (String ingredient in meal.ingredients) {
        String category = _categorizeIngredient(ingredient);
        if (!categorizedIngredients.containsKey(category)) {
          categorizedIngredients[category] = [];
        }
        if (!categorizedIngredients[category]!.contains(ingredient)) {
          categorizedIngredients[category]!.add(ingredient);
        }
      }
    }
    
    // Convert to ShoppingItem list
    List<ShoppingItem> shoppingList = [];
    categorizedIngredients.forEach((category, ingredients) {
      for (String ingredient in ingredients) {
        shoppingList.add(ShoppingItem(
          item: ingredient,
          category: category,
          checked: false,
        ));
      }
    });
    
    return shoppingList;
  }

  // Categorize ingredients based on type
  static String _categorizeIngredient(String ingredient) {
    String lowerIngredient = ingredient.toLowerCase();
    
    if (lowerIngredient.contains('chicken') || 
        lowerIngredient.contains('turkey') || 
        lowerIngredient.contains('beef') || 
        lowerIngredient.contains('pork') || 
        lowerIngredient.contains('salmon') || 
        lowerIngredient.contains('fish') || 
        lowerIngredient.contains('egg') ||
        lowerIngredient.contains('protein')) {
      return 'Protein';
    }
    
    if (lowerIngredient.contains('milk') || 
        lowerIngredient.contains('yogurt') || 
        lowerIngredient.contains('cheese') || 
        lowerIngredient.contains('cream')) {
      return 'Dairy';
    }
    
    if (lowerIngredient.contains('rice') || 
        lowerIngredient.contains('pasta') || 
        lowerIngredient.contains('quinoa') || 
        lowerIngredient.contains('oat') || 
        lowerIngredient.contains('bread')) {
      return 'Grains';
    }
    
    if (lowerIngredient.contains('broccoli') || 
        lowerIngredient.contains('spinach') || 
        lowerIngredient.contains('vegetable') || 
        lowerIngredient.contains('potato') ||
        lowerIngredient.contains('carrot') ||
        lowerIngredient.contains('onion')) {
      return 'Vegetables';
    }
    
    if (lowerIngredient.contains('banana') || 
        lowerIngredient.contains('apple') || 
        lowerIngredient.contains('berry') || 
        lowerIngredient.contains('avocado') ||
        lowerIngredient.contains('fruit')) {
      return 'Fruits';
    }
    
    if (lowerIngredient.contains('protein') || 
        lowerIngredient.contains('supplement') || 
        lowerIngredient.contains('vitamin')) {
      return 'Supplements';
    }
    
    if (lowerIngredient.contains('nut') || 
        lowerIngredient.contains('seed') || 
        lowerIngredient.contains('snack')) {
      return 'Snacks';
    }
    
    if (lowerIngredient.contains('honey') || 
        lowerIngredient.contains('sugar') || 
        lowerIngredient.contains('sweetener')) {
      return 'Sweeteners';
    }
    
    return 'Other';
  }

  // Filter meals by criteria
  static List<Meal> filterMeals({
    required List<Meal> meals,
    String? searchQuery,
    List<String>? tags,
    int? minCalories,
    int? maxCalories,
    int? minProtein,
    int? maxProtein,
  }) {
    return meals.where((meal) {
      // Search query filter
      if (searchQuery != null && searchQuery.isNotEmpty) {
        bool matchesSearch = meal.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
            meal.ingredients.any((ingredient) => 
                ingredient.toLowerCase().contains(searchQuery.toLowerCase()));
        if (!matchesSearch) return false;
      }
      
      // Tags filter
      if (tags != null && tags.isNotEmpty) {
        bool hasMatchingTag = tags.any((tag) => meal.tags.contains(tag));
        if (!hasMatchingTag) return false;
      }
      
      // Calories filter
      if (minCalories != null && meal.calories < minCalories) return false;
      if (maxCalories != null && meal.calories > maxCalories) return false;
      
      // Protein filter
      if (minProtein != null && meal.protein < minProtein) return false;
      if (maxProtein != null && meal.protein > maxProtein) return false;
      
      return true;
    }).toList();
  }

  // Calculate total nutrition from meal list
  static Map<String, int> calculateTotalNutrition(List<Meal> meals) {
    int totalCalories = 0;
    int totalProtein = 0;
    int totalPrepTime = 0;
    
    for (Meal meal in meals) {
      totalCalories += meal.calories;
      totalProtein += meal.protein;
      totalPrepTime += meal.prepTime;
    }
    
    return {
      'calories': totalCalories,
      'protein': totalProtein,
      'prepTime': totalPrepTime,
    };
  }

  // Get meal statistics
  static Map<String, dynamic> getMealStats(List<Meal> meals) {
    if (meals.isEmpty) {
      return {
        'averageCalories': 0,
        'averageProtein': 0,
        'averageRating': 0.0,
        'totalMeals': 0,
        'highProteinMeals': 0,
        'quickPrepMeals': 0,
      };
    }
    
    int totalCalories = 0;
    int totalProtein = 0;
    double totalRating = 0.0;
    int highProteinMeals = 0;
    int quickPrepMeals = 0;
    
    for (Meal meal in meals) {
      totalCalories += meal.calories;
      totalProtein += meal.protein;
      totalRating += meal.rating;
      
      if (meal.protein >= 30) highProteinMeals++;
      if (meal.prepTime <= 15) quickPrepMeals++;
    }
    
    return {
      'averageCalories': (totalCalories / meals.length).round(),
      'averageProtein': (totalProtein / meals.length).round(),
      'averageRating': totalRating / meals.length,
      'totalMeals': meals.length,
      'highProteinMeals': highProteinMeals,
      'quickPrepMeals': quickPrepMeals,
    };
  }

  // Get all available tags from meals
  static List<String> getAllTags(List<Meal> meals) {
    Set<String> tags = {};
    for (Meal meal in meals) {
      tags.addAll(meal.tags);
    }
    return tags.toList()..sort();
  }
}

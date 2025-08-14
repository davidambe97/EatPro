import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/meal.dart';
import '../models/shopping_item.dart';

class PreferenceService {
  static const String _userProfileKey = 'user_profile';
  static const String _mealFrequencyKey = 'meal_frequency';
  static const String _shoppingListKey = 'shopping_list';
  static const String _dailyProgressKey = 'daily_progress';
  static const String _weeklyPlanKey = 'weekly_plan';
  static const String _savedMealsKey = 'saved_meals';
  static const String _lastSyncKey = 'last_sync';
  static const String _onboardingStatusKey = 'onboarding_status';

  // User Profile Management
  static Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = jsonEncode({
      'currentWeight': profile.currentWeight,
      'targetWeight': profile.targetWeight,
      'timeframe': profile.timeframe,
      'dailyCalories': profile.dailyCalories,
      'dailyProtein': profile.dailyProtein,
      'currentCalories': profile.currentCalories,
      'currentProtein': profile.currentProtein,
      'profileImagePath': profile.profileImagePath,
      'selectedAvatar': profile.selectedAvatar,
      'displayName': profile.displayName,
    });
    await prefs.setString(_userProfileKey, profileJson);
  }

  static Future<UserProfile?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString(_userProfileKey);
    
    if (profileJson != null) {
      final profileMap = jsonDecode(profileJson) as Map<String, dynamic>;
      return UserProfile(
        currentWeight: profileMap['currentWeight']?.toDouble() ?? 0.0,
        targetWeight: profileMap['targetWeight']?.toDouble() ?? 0.0,
        timeframe: profileMap['timeframe'] ?? '',
        dailyCalories: profileMap['dailyCalories'] ?? 0,
        dailyProtein: profileMap['dailyProtein'] ?? 0,
        currentCalories: profileMap['currentCalories'] ?? 0,
        currentProtein: profileMap['currentProtein'] ?? 0,
        profileImagePath: profileMap['profileImagePath'],
        selectedAvatar: profileMap['selectedAvatar'],
        displayName: profileMap['displayName'] ?? 'Fitness Enthusiast',
      );
    }
    return null;
  }

  // Meal Frequency Management
  static Future<void> saveMealFrequency(String frequency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_mealFrequencyKey, frequency);
  }

  static Future<String> getMealFrequency() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_mealFrequencyKey) ?? 'weekly';
  }

  // Shopping List Management
  static Future<void> saveShoppingList(List<ShoppingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = items.map((item) => {
      'item': item.item,
      'checked': item.checked,
      'category': item.category,
    }).toList();
    await prefs.setString(_shoppingListKey, jsonEncode(itemsJson));
  }

  static Future<List<ShoppingItem>> getShoppingList() async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = prefs.getString(_shoppingListKey);
    
    if (itemsJson != null) {
      final itemsList = jsonDecode(itemsJson) as List;
      return itemsList.map((item) => ShoppingItem(
        item: item['item'],
        checked: item['checked'] ?? false,
        category: item['category'],
      )).toList();
    }
    
    // Return preloaded shopping items if no saved items exist
    return _getPreloadedShoppingItems();
  }
  
  static List<ShoppingItem> _getPreloadedShoppingItems() {
    return [
      ShoppingItem(item: 'Chicken breast', category: 'Protein', checked: false),
      ShoppingItem(item: 'Quinoa', category: 'Grains', checked: false),
      ShoppingItem(item: 'Greek yogurt', category: 'Dairy', checked: false),
      ShoppingItem(item: 'Mixed vegetables', category: 'Vegetables', checked: false),
      ShoppingItem(item: 'Whey protein', category: 'Supplements', checked: false),
      ShoppingItem(item: 'Almonds', category: 'Nuts', checked: false),
      ShoppingItem(item: 'Salmon fillet', category: 'Protein', checked: false),
      ShoppingItem(item: 'Oats', category: 'Grains', checked: false),
    ];
  }

  // Daily Progress Management
  static Future<void> saveDailyProgress({
    required int calories,
    required int protein,
    required DateTime date,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final progressKey = '$_dailyProgressKey$dateKey';
    
    final progressJson = jsonEncode({
      'calories': calories,
      'protein': protein,
      'date': date.toIso8601String(),
    });
    await prefs.setString(progressKey, progressJson);
  }

  static Future<Map<String, int>?> getDailyProgress(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final progressKey = '$_dailyProgressKey$dateKey';
    
    final progressJson = prefs.getString(progressKey);
    if (progressJson != null) {
      final progressMap = jsonDecode(progressJson) as Map<String, dynamic>;
      return {
        'calories': progressMap['calories'] ?? 0,
        'protein': progressMap['protein'] ?? 0,
      };
    }
    return null;
  }

  // Weekly Plan Management
  static Future<void> saveWeeklyPlan(Map<String, dynamic> weeklyPlan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_weeklyPlanKey, jsonEncode(weeklyPlan));
  }

  static Future<Map<String, dynamic>?> getWeeklyPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final planJson = prefs.getString(_weeklyPlanKey);
    
    if (planJson != null) {
      return jsonDecode(planJson) as Map<String, dynamic>;
    }
    return null;
  }

  // Saved Meals Management
  static Future<void> saveMeals(List<Meal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final mealsJson = meals.map((meal) => {
      'id': meal.id,
      'name': meal.name,
      'calories': meal.calories,
      'protein': meal.protein,
      'prepTime': meal.prepTime,
      'tags': meal.tags,
      'emoji': meal.emoji,
      'rating': meal.rating,
      'ingredients': meal.ingredients,
    }).toList();
    await prefs.setString(_savedMealsKey, jsonEncode(mealsJson));
  }

  static Future<List<Meal>> getSavedMeals() async {
    final prefs = await SharedPreferences.getInstance();
    final mealsJson = prefs.getString(_savedMealsKey);
    
    if (mealsJson != null) {
      final mealsList = jsonDecode(mealsJson) as List;
      return mealsList.map((meal) => Meal(
        id: meal['id'],
        name: meal['name'],
        calories: meal['calories'],
        protein: meal['protein'],
        prepTime: meal['prepTime'],
        tags: List<String>.from(meal['tags']),
        emoji: meal['emoji'],
        rating: meal['rating']?.toDouble() ?? 0.0,
        ingredients: List<String>.from(meal['ingredients']),
      )).toList();
    }
    
    // Return preloaded meals if no saved meals exist
    return _getPreloadedMeals();
  }
  
  static List<Meal> _getPreloadedMeals() {
    return [
      Meal(
        id: '1',
        name: 'Power Bowl Supreme',
        calories: 850,
        protein: 42,
        prepTime: 15,
        tags: ['High Protein', 'Quick Prep', 'Complete Meal'],
        emoji: '🍲',
        rating: 4.8,
        ingredients: ['Chicken breast', 'Quinoa', 'Mixed vegetables', 'Avocado', 'Olive oil'],
      ),
      Meal(
        id: '2',
        name: 'Protein Packed Oats',
        calories: 650,
        protein: 35,
        prepTime: 10,
        tags: ['High Protein', 'Breakfast', 'Quick Prep'],
        emoji: '🥣',
        rating: 4.6,
        ingredients: ['Oats', 'Whey protein', 'Banana', 'Almonds', 'Honey'],
      ),
      Meal(
        id: '3',
        name: 'Lean Turkey Wrap',
        calories: 450,
        protein: 28,
        prepTime: 8,
        tags: ['High Protein', 'Lunch', 'Quick Prep'],
        emoji: '🥪',
        rating: 4.4,
        ingredients: ['Turkey breast', 'Whole wheat wrap', 'Spinach', 'Tomato', 'Mustard'],
      ),
      Meal(
        id: '4',
        name: 'Salmon Quinoa Bowl',
        calories: 720,
        protein: 38,
        prepTime: 20,
        tags: ['High Protein', 'Omega-3', 'Complete Meal'],
        emoji: '🐟',
        rating: 4.7,
        ingredients: ['Salmon fillet', 'Quinoa', 'Broccoli', 'Cherry tomatoes', 'Lemon'],
      ),
      Meal(
        id: '5',
        name: 'Greek Yogurt Parfait',
        calories: 380,
        protein: 25,
        prepTime: 5,
        tags: ['High Protein', 'Breakfast', 'Snack'],
        emoji: '🍯',
        rating: 4.5,
        ingredients: ['Greek yogurt', 'Berries', 'Granola', 'Honey', 'Chia seeds'],
      ),
      Meal(
        id: '6',
        name: 'Chicken Stir Fry',
        calories: 580,
        protein: 45,
        prepTime: 18,
        tags: ['High Protein', 'Quick Prep', 'Complete Meal'],
        emoji: '🥘',
        rating: 4.6,
        ingredients: ['Chicken breast', 'Mixed vegetables', 'Soy sauce', 'Ginger', 'Garlic'],
      ),
    ];
  }

  // Last Sync Management
  static Future<void> saveLastSync(DateTime dateTime) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastSyncKey, dateTime.toIso8601String());
  }

  static Future<DateTime?> getLastSync() async {
    final prefs = await SharedPreferences.getInstance();
    final syncString = prefs.getString(_lastSyncKey);
    
    if (syncString != null) {
      return DateTime.parse(syncString);
    }
    return null;
  }

  // Clear all data
  static Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Check if first time user
  static Future<bool> isFirstTimeUser() async {
    final prefs = await SharedPreferences.getInstance();
    return !prefs.containsKey(_userProfileKey);
  }

  // Get app usage statistics
  static Future<Map<String, dynamic>> getAppStats() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    
    int totalMeals = 0;
    int totalShoppingItems = 0;
    int completedDays = 0;
    
    for (String key in keys) {
      if (key.startsWith(_dailyProgressKey)) {
        completedDays++;
      }
    }
    
    return {
      'totalMeals': totalMeals,
      'totalShoppingItems': totalShoppingItems,
      'completedDays': completedDays,
      'lastSync': await getLastSync(),
    };
  }

  // Onboarding Status Management
  static Future<void> setOnboardingStatus(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingStatusKey, completed);
  }

  static Future<bool> getOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingStatusKey) ?? false;
  }
}

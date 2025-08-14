class NutritionCalculator {
  // Calculate daily calorie needs based on weight, activity level, and goals
  static int calculateDailyCalories({
    required double currentWeight,
    required double targetWeight,
    required String timeframe,
    required String activityLevel,
    required String gender,
  }) {
    // Basal Metabolic Rate (BMR) calculation using Mifflin-St Jeor Equation
    double bmr;
    if (gender.toLowerCase() == 'male') {
      bmr = (10 * currentWeight) + (6.25 * 175) - (5 * 25) + 5; // Assuming average height and age
    } else {
      bmr = (10 * currentWeight) + (6.25 * 162) - (5 * 25) - 161; // Assuming average height and age
    }

    // Activity multiplier
    double activityMultiplier = _getActivityMultiplier(activityLevel);
    double tdee = bmr * activityMultiplier;

    // Goal adjustment
    double weightDifference = targetWeight - currentWeight;
    int weeksInTimeframe = _extractWeeks(timeframe);
    double weeklyCalorieAdjustment = (weightDifference * 7700) / weeksInTimeframe; // 7700 calories = 1kg
    double dailyCalorieAdjustment = weeklyCalorieAdjustment / 7;

    int dailyCalories = (tdee + dailyCalorieAdjustment).round();
    
    // Ensure minimum calorie intake
    return dailyCalories < 1200 ? 1200 : dailyCalories;
  }

  // Calculate daily protein needs
  static int calculateDailyProtein({
    required double weight,
    required String activityLevel,
    required String goal,
  }) {
    double proteinPerKg;
    
    switch (goal.toLowerCase()) {
      case 'bulk':
      case 'muscle_gain':
        proteinPerKg = 2.0; // 2g per kg for muscle building
        break;
      case 'maintain':
        proteinPerKg = 1.6; // 1.6g per kg for maintenance
        break;
      case 'cut':
      case 'weight_loss':
        proteinPerKg = 2.2; // 2.2g per kg for weight loss
        break;
      default:
        proteinPerKg = 1.8; // Default moderate protein
    }

    // Adjust for activity level
    if (activityLevel == 'very_active') {
      proteinPerKg += 0.2;
    }

    return (weight * proteinPerKg).round();
  }

  // Calculate weight progress percentage
  static double calculateWeightProgress(double currentWeight, double targetWeight) {
    if (targetWeight == 0) return 0.0;
    
    // Assuming starting weight is between current and target
    double startingWeight = currentWeight < targetWeight 
        ? currentWeight - (targetWeight - currentWeight) * 0.5
        : currentWeight + (currentWeight - targetWeight) * 0.5;
    
    double totalProgress = (targetWeight - startingWeight).abs();
    double currentProgress = (currentWeight - startingWeight).abs();
    
    return (currentProgress / totalProgress).clamp(0.0, 1.0);
  }

  // Calculate daily progress percentages
  static double calculateCaloriesProgress(int currentCalories, int targetCalories) {
    if (targetCalories == 0) return 0.0;
    return (currentCalories / targetCalories).clamp(0.0, 1.0);
  }

  static double calculateProteinProgress(int currentProtein, int targetProtein) {
    if (targetProtein == 0) return 0.0;
    return (currentProtein / targetProtein).clamp(0.0, 1.0);
  }

  // Generate meal rotation based on frequency
  static List<Map<String, dynamic>> generateMealRotation({
    required List<Map<String, dynamic>> availableMeals,
    required String frequency,
    int weekNumber = 1,
  }) {
    List<Map<String, dynamic>> rotation = [];
    
    switch (frequency) {
      case 'weekly':
        // 7 meals per week
        for (int i = 0; i < 7; i++) {
          int mealIndex = (i + (weekNumber - 1) * 7) % availableMeals.length;
          rotation.add({
            ...availableMeals[mealIndex],
            'day': i + 1,
            'week': weekNumber,
          });
        }
        break;
        
      case 'split':
        // 14 meals per week (2 meals per day)
        for (int i = 0; i < 14; i++) {
          int mealIndex = (i + (weekNumber - 1) * 14) % availableMeals.length;
          rotation.add({
            ...availableMeals[mealIndex],
            'day': (i ~/ 2) + 1,
            'meal': (i % 2) + 1,
            'week': weekNumber,
          });
        }
        break;
        
      case 'daily':
        // 21 meals per week (3 meals per day)
        for (int i = 0; i < 21; i++) {
          int mealIndex = (i + (weekNumber - 1) * 21) % availableMeals.length;
          rotation.add({
            ...availableMeals[mealIndex],
            'day': (i ~/ 3) + 1,
            'meal': (i % 3) + 1,
            'week': weekNumber,
          });
        }
        break;
    }
    
    return rotation;
  }

  // Calculate macro distribution
  static Map<String, int> calculateMacroDistribution({
    required int totalCalories,
    required int proteinGrams,
    String goal = 'maintain',
  }) {
    int proteinCalories = proteinGrams * 4;
    int remainingCalories = totalCalories - proteinCalories;
    
    double fatPercentage;
    switch (goal.toLowerCase()) {
      case 'bulk':
        fatPercentage = 0.25; // 25% fat for bulking
        break;
      case 'cut':
        fatPercentage = 0.30; // 30% fat for cutting
        break;
      default:
        fatPercentage = 0.25; // 25% fat for maintenance
    }
    
    int fatCalories = (totalCalories * fatPercentage).round();
    int carbCalories = remainingCalories - fatCalories;
    
    return {
      'protein': proteinGrams,
      'fat': (fatCalories / 9).round(),
      'carbs': (carbCalories / 4).round(),
    };
  }

  // Helper methods
  static double _getActivityMultiplier(String activityLevel) {
    switch (activityLevel.toLowerCase()) {
      case 'sedentary':
        return 1.2;
      case 'light':
        return 1.375;
      case 'moderate':
        return 1.55;
      case 'active':
        return 1.725;
      case 'very_active':
        return 1.9;
      default:
        return 1.55;
    }
  }

  static int _extractWeeks(String timeframe) {
    // Extract number of weeks from timeframe string
    // e.g., "12 weeks" -> 12
    RegExp regex = RegExp(r'(\d+)');
    Match? match = regex.firstMatch(timeframe);
    return match != null ? int.parse(match.group(1)!) : 12;
  }
}

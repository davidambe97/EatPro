import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF3B82F6);
  static const Color secondary = Color(0xFF8B5CF6);
  static const Color tertiary = Color(0xFFEC4899);
  static const Color accent = Color(0xFFF97316);
  static const Color success = Color(0xFF10B981);
  static const Color info = Color(0xFF14B8A6);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF1E2A38);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);
  
  // Background Colors
  static const Color background = Color(0xFFFAF9F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  
  // Category Colors
  static const Color protein = Color(0xFFF97316);
  static const Color dairy = Color(0xFF3B82F6);
  static const Color grains = Color(0xFF8B5CF6);
  static const Color vegetables = Color(0xFF10B981);
  static const Color fruits = Color(0xFFEC4899);
  static const Color supplements = Color(0xFFF59E0B);
  static const Color snacks = Color(0xFF6B7280);
  static const Color sweeteners = Color(0xFF14B8A6);
}

class AppDimensions {
  // Padding
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  
  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 20.0;
  
  // Card Elevation
  static const double elevationSmall = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationLarge = 8.0;
  
  // Button Heights
  static const double buttonHeight = 48.0;
  static const double buttonHeightSmall = 40.0;
  
  // Icon Sizes
  static const double iconSmall = 16.0;
  static const double iconMedium = 20.0;
  static const double iconLarge = 24.0;
  static const double iconXLarge = 32.0;
}

class AppDefaults {
  // User Profile Defaults
  static const double defaultCurrentWeight = 75.0;
  static const double defaultTargetWeight = 80.0;
  static const String defaultTimeframe = '12 weeks';
  static const int defaultDailyCalories = 2500;
  static const int defaultDailyProtein = 180;
  
  // Meal Frequency Options
  static const List<String> mealFrequencies = ['weekly', 'split', 'daily'];
  static const Map<String, String> frequencyLabels = {
    'weekly': 'Weekly (7 meals)',
    'split': 'Split (14 meals)',
    'daily': 'Daily (21 meals)',
  };
  
  // Activity Levels
  static const List<String> activityLevels = ['sedentary', 'light', 'moderate', 'active', 'very_active'];
  static const Map<String, String> activityLabels = {
    'sedentary': 'Sedentary',
    'light': 'Lightly Active',
    'moderate': 'Moderately Active',
    'active': 'Very Active',
    'very_active': 'Extremely Active',
  };
}

class AppStrings {
  // App Info
  static const String appName = 'Bulk in a Bowl';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'A muscle meal rotation planner for gym-goers and fitness enthusiasts.';
  
  // Navigation Labels
  static const String homeLabel = 'Home';
  static const String planLabel = 'Plan';
  static const String mealsLabel = 'Meals';
  static const String shoppingLabel = 'Shopping';
  static const String profileLabel = 'Profile';
  
  // Section Headers
  static const String todayProgress = 'Today\'s Progress';
  static const String mealFrequency = 'Meal Frequency';
  static const String currentMeal = 'Current Meal';
  static const String quickActions = 'Quick Actions';
  static const String weeklyPlan = 'Weekly Plan';
  static const String mealBank = 'Meal Bank';
  static const String shoppingList = 'Shopping List';
  static const String userStats = 'Your Stats';
  static const String goalTracking = 'Goal Tracking';
  static const String settings = 'Settings';
  
  // Action Buttons
  static const String addMeal = 'Add Meal';
  static const String viewPlan = 'View Plan';
  static const String addItem = 'Add Item';
  static const String exportData = 'Export Data';
  static const String editProfile = 'Edit Profile';
  
  // Messages
  static const String comingSoon = 'Feature coming soon!';
  static const String mealAdded = 'Meal added to your plan!';
  static const String ingredientsAdded = 'Ingredients added to shopping list!';
  static const String dayCompleted = 'Great job! Day completed!';
  static const String itemPurchased = 'Item marked as purchased!';
}

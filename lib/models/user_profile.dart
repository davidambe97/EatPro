class UserProfile {
  final double currentWeight;
  final double targetWeight;
  final String timeframe;
  final int dailyCalories;
  final int dailyProtein;
  int currentCalories;
  int currentProtein;
  final String? profileImagePath; // Path to uploaded image
  final String? selectedAvatar; // Selected avatar emoji or identifier
  final String displayName; // User's display name
  
  UserProfile({
    required this.currentWeight,
    required this.targetWeight,
    required this.timeframe,
    required this.dailyCalories,
    required this.dailyProtein,
    this.currentCalories = 0,
    this.currentProtein = 0,
    this.profileImagePath,
    this.selectedAvatar,
    this.displayName = 'Fitness Enthusiast',
  });

  double get weightProgress => (currentWeight / targetWeight).clamp(0.0, 1.0);
  double get caloriesProgress => (currentCalories / dailyCalories).clamp(0.0, 1.0);
  double get proteinProgress => (currentProtein / dailyProtein).clamp(0.0, 1.0);
  
  UserProfile copyWith({
    double? currentWeight,
    double? targetWeight,
    String? timeframe,
    int? dailyCalories,
    int? dailyProtein,
    int? currentCalories,
    int? currentProtein,
    String? profileImagePath,
    String? selectedAvatar,
    String? displayName,
  }) {
    return UserProfile(
      currentWeight: currentWeight ?? this.currentWeight,
      targetWeight: targetWeight ?? this.targetWeight,
      timeframe: timeframe ?? this.timeframe,
      dailyCalories: dailyCalories ?? this.dailyCalories,
      dailyProtein: dailyProtein ?? this.dailyProtein,
      currentCalories: currentCalories ?? this.currentCalories,
      currentProtein: currentProtein ?? this.currentProtein,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      selectedAvatar: selectedAvatar ?? this.selectedAvatar,
      displayName: displayName ?? this.displayName,
    );
  }
}

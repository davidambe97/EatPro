import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user_profile.dart';
import '../models/meal.dart';
import '../widgets/progress_card.dart';
import '../widgets/gradient_button.dart';
import '../widgets/meal_card.dart';
import '../widgets/meal_frequency_selector.dart';
import '../utils/constants.dart';

class HomeScreen extends StatefulWidget {
  final UserProfile userProfile;
  final String selectedFrequency;
  final Function(String) onFrequencyChanged;
  final Function(int) onCaloriesUpdated;
  final Function(int) onProteinUpdated;
  final Function(Meal) onMealAdded;
  final Function(Meal) onMealAddedToPlan;
  final Function(List<String>) onIngredientsAddedToShopping;
  final VoidCallback onNavigateToMeals;
  final VoidCallback onNavigateToPlan;

  const HomeScreen({
    super.key,
    required this.userProfile,
    required this.selectedFrequency,
    required this.onFrequencyChanged,
    required this.onCaloriesUpdated,
    required this.onProteinUpdated,
    required this.onMealAdded,
    required this.onMealAddedToPlan,
    required this.onIngredientsAddedToShopping,
    required this.onNavigateToMeals,
    required this.onNavigateToPlan,
  });

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late UserProfile userProfile;
  late String selectedFrequency;

  @override
  void initState() {
    super.initState();
    userProfile = widget.userProfile;
    selectedFrequency = widget.selectedFrequency;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Simulate refresh
            await Future.delayed(Duration(seconds: 1));
          },
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroSection(),
                SizedBox(height: 24),
                _buildProgressSection(),
                SizedBox(height: 24),
                _buildFrequencySelector(),
                SizedBox(height: 24),
                _buildCurrentMealSection(),
                SizedBox(height: 24),
                _buildQuickActions(),
                SizedBox(height: 100), // Bottom padding for navigation
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF3B82F6),
            Color(0xFF8B5CF6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back!',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Bulk in a Bowl',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.fitness_center,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            'Ready to crush your fitness goals today?',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Today\'s Progress',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
            children: [
              GestureDetector(
                onTap: () => _showCaloriesUpdateDialog(),
                child: ProgressCard(
                  title: 'Calories',
                  current: userProfile.currentCalories,
                  target: userProfile.dailyCalories,
                  gradientStart: Color(0xFFF97316),
                  gradientEnd: Color(0xFFEC4899),
                  icon: Icons.local_fire_department,
                  unit: ' kcal',
                ),
              ),
              GestureDetector(
                onTap: () => _showProteinUpdateDialog(),
                child: ProgressCard(
                  title: 'Protein',
                  current: userProfile.currentProtein,
                  target: userProfile.dailyProtein,
                  gradientStart: Color(0xFF8B5CF6),
                  gradientEnd: Color(0xFF3B82F6),
                  icon: Icons.fitness_center,
                  unit: 'g',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCaloriesUpdateDialog() {
    HapticFeedback.lightImpact();
    
    final _caloriesController = TextEditingController(
      text: userProfile.currentCalories.toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.local_fire_department, color: Color(0xFFF97316)),
            SizedBox(width: 8),
            Text('Update Calories'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('How many calories have you consumed today?'),
            SizedBox(height: 16),
            TextField(
              controller: _caloriesController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Calories',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.local_fire_department),
                suffixText: 'kcal',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final calories = int.tryParse(_caloriesController.text);
              if (calories != null && calories >= 0) {
                widget.onCaloriesUpdated(calories);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Calories updated to $calories kcal'),
                    backgroundColor: Color(0xFFF97316),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFF97316),
              foregroundColor: Colors.white,
            ),
            child: Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showProteinUpdateDialog() {
    HapticFeedback.lightImpact();
    
    final _proteinController = TextEditingController(
      text: userProfile.currentProtein.toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.fitness_center, color: Color(0xFF8B5CF6)),
            SizedBox(width: 8),
            Text('Update Protein'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('How much protein have you consumed today?'),
            SizedBox(height: 16),
            TextField(
              controller: _proteinController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Protein',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.fitness_center),
                suffixText: 'g',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final protein = int.tryParse(_proteinController.text);
              if (protein != null && protein >= 0) {
                widget.onProteinUpdated(protein);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Protein updated to $protein g'),
                    backgroundColor: Color(0xFF8B5CF6),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF8B5CF6),
              foregroundColor: Colors.white,
            ),
            child: Text('Update'),
          ),
        ],
      ),
    );
  }

  Widget _buildFrequencySelector() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppDimensions.paddingLarge),
      child: MealFrequencySelector(
        selectedFrequency: selectedFrequency,
        onFrequencyChanged: _updateFrequency,
      ),
    );
  }

  Widget _buildCurrentMealSection() {
    // Get the appropriate meal based on selected frequency
    final currentMeal = _getCurrentMealForFrequency(selectedFrequency);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current Meal',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: 16),
          MealCard(
            meal: currentMeal,
            onTap: () => _showMealDetails(currentMeal),
          ),
        ],
      ),
    );
  }

  Meal _getCurrentMealForFrequency(String frequency) {
    switch (frequency) {
      case 'weekly':
        return Meal(
          id: '1',
          name: "Power Bowl Supreme",
          calories: 850,
          protein: 42,
          prepTime: 15,
          tags: ["High Protein", "Quick Prep"],
          emoji: "🍲",
          rating: 4.8,
          ingredients: ["Chicken breast", "Quinoa", "Mixed vegetables", "Avocado"],
        );
      case 'split':
        return Meal(
          id: '2',
          name: "Protein Packed Oats",
          calories: 650,
          protein: 35,
          prepTime: 10,
          tags: ["High Protein", "Breakfast", "Quick Prep"],
          emoji: "🥣",
          rating: 4.6,
          ingredients: ["Oats", "Whey protein", "Banana", "Almonds", "Honey"],
        );
      case 'daily':
        return Meal(
          id: '3',
          name: "Lean Turkey Wrap",
          calories: 450,
          protein: 28,
          prepTime: 8,
          tags: ["High Protein", "Lunch", "Quick Prep"],
          emoji: "🥪",
          rating: 4.4,
          ingredients: ["Turkey breast", "Whole wheat wrap", "Spinach", "Tomato", "Mustard"],
        );
      default:
        return Meal(
          id: '1',
          name: "Power Bowl Supreme",
          calories: 850,
          protein: 42,
          prepTime: 15,
          tags: ["High Protein", "Quick Prep"],
          emoji: "🍲",
          rating: 4.8,
          ingredients: ["Chicken breast", "Quinoa", "Mixed vegetables", "Avocado"],
        );
    }
  }

  void _showMealDetails(Meal meal) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with close button
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF3B82F6),
                      Color(0xFF8B5CF6),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(meal.emoji, style: TextStyle(fontSize: 30)),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meal.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.star, color: Colors.amber, size: 16),
                              Text(
                                ' ${meal.rating}',
                                style: TextStyle(color: Colors.white, fontSize: 14),
                              ),
                              SizedBox(width: 12),
                              Icon(Icons.access_time, color: Colors.white70, size: 16),
                              Text(
                                ' ${meal.prepTime} min',
                                style: TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nutrition Section
                      Text(
                        'Nutrition Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildNutritionCard(
                              'Calories',
                              '${meal.calories}',
                              'kcal',
                              Color(0xFFF97316),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: _buildNutritionCard(
                              'Protein',
                              '${meal.protein}',
                              'g',
                              Color(0xFF8B5CF6),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      
                      // Tags Section
                      Text(
                        'Tags',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: meal.tags.map((tag) => Chip(
                          label: Text(tag),
                          backgroundColor: Color(0xFF3B82F6).withOpacity(0.1),
                          labelStyle: TextStyle(
                            color: Color(0xFF3B82F6),
                            fontWeight: FontWeight.w600,
                          ),
                        )).toList(),
                      ),
                      SizedBox(height: 24),
                      
                      // Ingredients Section
                      Text(
                        'Ingredients',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Column(
                          children: meal.ingredients.map((ingredient) => Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Icon(Icons.circle, size: 8, color: Color(0xFF3B82F6)),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    ingredient,
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                          )).toList(),
                        ),
                      ),
                      SizedBox(height: 24),
                      
                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: GradientButton(
                              text: 'Add to Plan',
                              onPressed: () {
                                Navigator.pop(context);
                                widget.onMealAddedToPlan(meal);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${meal.name} added to your plan!'),
                                    backgroundColor: Color(0xFF10B981),
                                  ),
                                );
                              },
                              gradientColors: [Color(0xFF10B981), Color(0xFF14B8A6)],
                              icon: Icons.add,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: GradientButton(
                              text: 'Add to Shopping',
                              onPressed: () {
                                Navigator.pop(context);
                                widget.onIngredientsAddedToShopping(meal.ingredients);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Ingredients added to shopping list!'),
                                    backgroundColor: Color(0xFF8B5CF6),
                                  ),
                                );
                              },
                              gradientColors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                              icon: Icons.shopping_cart,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNutritionCard(String label, String value, String unit, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              color: color.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GradientButton(
                  text: 'Add Meal',
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    widget.onNavigateToMeals();
                  },
                  gradientColors: [Color(0xFF10B981), Color(0xFF14B8A6)],
                  icon: Icons.add,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: GradientButton(
                  text: 'View Plan',
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    widget.onNavigateToPlan();
                  },
                  gradientColors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                  icon: Icons.calendar_today,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _updateFrequency(String frequency) {
    HapticFeedback.lightImpact();
    setState(() {
      selectedFrequency = frequency;
    });
    widget.onFrequencyChanged(frequency);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/meal.dart';

// Add to pubspec.yaml if not already present:
// intl: ^0.18.0

// Extended meal data for plan screen
class PlanMeal {
  final String day;
  final Meal meal;
  final bool completed;
  final List<String> instructions;
  
  const PlanMeal({
    required this.day,
    required this.meal,
    required this.completed,
    required this.instructions,
  });
}

class PlanScreen extends StatefulWidget {
  final List<Meal> meals;
  final String selectedFrequency;
  
  const PlanScreen({
    Key? key,
    required this.meals,
    required this.selectedFrequency,
  }) : super(key: key);

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late DateTime _selectedMonth;
  late int _selectedWeekIndex;
  late List<List<DateTime>> _weekBuckets;
  
  // Sample data for different months and weeks - replace with actual data from user selections
  Map<String, List<PlanMeal>> _monthlyMeals = {};
  
  List<PlanMeal> get _currentWeekMeals {
    final monthKey = '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}';
    final weekKey = 'week${_selectedWeekIndex + 1}';
    final fullKey = '$monthKey-$weekKey';
    
    // Return meals for current month/week, or generate default meals if none exist
    return _monthlyMeals[fullKey] ?? _generateDefaultMealsForWeek();
  }
  
  List<PlanMeal> _generateDefaultMealsForWeek() {
    // Generate different meals based on month and week
    final month = _selectedMonth.month;
    final week = _selectedWeekIndex + 1;
    
    // Different meal themes for different months
    List<Meal> availableMeals = [];
    
    if (month == 1 || month == 2) { // Winter months
      availableMeals = [
        Meal(
          id: 'winter1',
          name: 'Hearty Beef Stew',
          calories: 520,
          protein: 45,
          prepTime: 45,
          tags: ['winter', 'beef', 'stew'],
          emoji: '🍲',
          rating: 4.6,
          ingredients: ['Beef chunks', 'Potatoes', 'Carrots', 'Onions', 'Beef broth', 'Herbs'],
        ),
        Meal(
          id: 'winter2',
          name: 'Chicken Noodle Soup',
          calories: 380,
          protein: 32,
          prepTime: 30,
          tags: ['winter', 'chicken', 'soup'],
          emoji: '🍜',
          rating: 4.3,
          ingredients: ['Chicken breast', 'Egg noodles', 'Vegetables', 'Chicken broth', 'Herbs'],
        ),
        Meal(
          id: 'winter3',
          name: 'Baked Salmon',
          calories: 450,
          protein: 38,
          prepTime: 25,
          tags: ['winter', 'fish', 'baked'],
          emoji: '🐟',
          rating: 4.5,
          ingredients: ['Salmon fillet', 'Lemon', 'Herbs', 'Olive oil', 'Garlic'],
        ),
      ];
    } else if (month >= 3 && month <= 5) { // Spring months
      availableMeals = [
        Meal(
          id: 'spring1',
          name: 'Spring Vegetable Pasta',
          calories: 420,
          protein: 28,
          prepTime: 20,
          tags: ['spring', 'vegetarian', 'pasta'],
          emoji: '🍝',
          rating: 4.2,
          ingredients: ['Pasta', 'Asparagus', 'Peas', 'Cherry tomatoes', 'Parmesan', 'Olive oil'],
        ),
        Meal(
          id: 'spring2',
          name: 'Grilled Chicken Salad',
          calories: 380,
          protein: 35,
          prepTime: 18,
          tags: ['spring', 'chicken', 'salad'],
          emoji: '🥗',
          rating: 4.4,
          ingredients: ['Chicken breast', 'Mixed greens', 'Strawberries', 'Nuts', 'Balsamic vinaigrette'],
        ),
        Meal(
          id: 'spring3',
          name: 'Lemon Herb Fish',
          calories: 410,
          protein: 36,
          prepTime: 22,
          tags: ['spring', 'fish', 'herbs'],
          emoji: '🐠',
          rating: 4.1,
          ingredients: ['White fish', 'Lemon', 'Fresh herbs', 'Butter', 'Garlic'],
        ),
      ];
    } else if (month >= 6 && month <= 8) { // Summer months
      availableMeals = [
        Meal(
          id: 'summer1',
          name: 'BBQ Grilled Steak',
          calories: 580,
          protein: 48,
          prepTime: 25,
          tags: ['summer', 'bbq', 'steak'],
          emoji: '🥩',
          rating: 4.8,
          ingredients: ['Ribeye steak', 'BBQ sauce', 'Corn on cob', 'Grilled vegetables'],
        ),
        Meal(
          id: 'summer2',
          name: 'Fresh Caprese Salad',
          calories: 320,
          protein: 18,
          prepTime: 10,
          tags: ['summer', 'vegetarian', 'salad'],
          emoji: '🍅',
          rating: 4.3,
          ingredients: ['Fresh mozzarella', 'Tomatoes', 'Basil', 'Balsamic glaze', 'Olive oil'],
        ),
        Meal(
          id: 'summer3',
          name: 'Grilled Shrimp Skewers',
          calories: 390,
          protein: 42,
          prepTime: 20,
          tags: ['summer', 'seafood', 'grilled'],
          emoji: '🦐',
          rating: 4.6,
          ingredients: ['Shrimp', 'Lemon', 'Garlic', 'Herbs', 'Olive oil'],
        ),
      ];
    } else { // Fall months
      availableMeals = [
        Meal(
          id: 'fall1',
          name: 'Pumpkin Risotto',
          calories: 480,
          protein: 22,
          prepTime: 35,
          tags: ['fall', 'vegetarian', 'risotto'],
          emoji: '🎃',
          rating: 4.4,
          ingredients: ['Arborio rice', 'Pumpkin puree', 'Parmesan', 'Sage', 'Vegetable broth'],
        ),
        Meal(
          id: 'fall2',
          name: 'Apple Cider Pork',
          calories: 520,
          protein: 38,
          prepTime: 40,
          tags: ['fall', 'pork', 'apples'],
          emoji: '🍎',
          rating: 4.5,
          ingredients: ['Pork chops', 'Apple cider', 'Apples', 'Onions', 'Herbs'],
        ),
        Meal(
          id: 'fall3',
          name: 'Butternut Squash Soup',
          calories: 360,
          protein: 16,
          prepTime: 30,
          tags: ['fall', 'vegetarian', 'soup'],
          emoji: '🥣',
          rating: 4.2,
          ingredients: ['Butternut squash', 'Onions', 'Coconut milk', 'Spices', 'Vegetable broth'],
        ),
      ];
    }
    
    // Add some universal meals
    availableMeals.addAll([
      Meal(
        id: 'universal1',
        name: 'Turkey Stir Fry',
        calories: 480,
        protein: 35,
        prepTime: 20,
        tags: ['stir-fry', 'turkey', 'vegetables'],
        emoji: '🥘',
        rating: 4.1,
        ingredients: ['Ground turkey', 'Mixed vegetables', 'Soy sauce', 'Ginger', 'Garlic', 'Brown rice'],
      ),
      Meal(
        id: 'universal2',
        name: 'Beef Tacos',
        calories: 550,
        protein: 40,
        prepTime: 18,
        tags: ['mexican', 'beef', 'tacos'],
        emoji: '🌮',
        rating: 4.7,
        ingredients: ['Lean ground beef', 'Taco seasoning', 'Corn tortillas', 'Lettuce', 'Tomatoes', 'Cheese'],
      ),
      Meal(
        id: 'universal3',
        name: 'Pasta Primavera',
        calories: 420,
        protein: 28,
        prepTime: 22,
        tags: ['pasta', 'vegetarian', 'italian'],
        emoji: '🍝',
        rating: 4.0,
        ingredients: ['Whole wheat pasta', 'Mixed vegetables', 'Olive oil', 'Garlic', 'Parmesan cheese', 'Fresh herbs'],
      ),
    ]);
    
    // Generate 7 meals for the week, cycling through available meals
    List<PlanMeal> weekMeals = [];
    final daysOfWeek = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    
    for (int i = 0; i < 7; i++) {
      final mealIndex = (week * 7 + i) % availableMeals.length;
      final meal = availableMeals[mealIndex];
      
      weekMeals.add(PlanMeal(
        day: daysOfWeek[i],
        meal: meal,
        completed: false, // In production, this would be loaded from user data
        instructions: _generateInstructionsForMeal(meal.name),
      ));
    }
    
         return weekMeals;
   }
   
   List<String> _generateInstructionsForMeal(String mealName) {
     // Generate different instructions based on meal type
     if (mealName.contains('Stew') || mealName.contains('Soup')) {
       return [
         'Heat oil in a large pot over medium heat',
         'Add chopped vegetables and sauté until softened',
         'Add meat and brown on all sides',
         'Pour in broth and bring to a boil',
         'Reduce heat and simmer for 30-45 minutes until meat is tender',
         'Season with salt, pepper, and herbs to taste',
       ];
     } else if (mealName.contains('Salad')) {
       return [
         'Wash and prepare all vegetables',
         'Cook protein (if any) and let cool',
         'Chop vegetables into bite-sized pieces',
         'Combine all ingredients in a large bowl',
         'Prepare dressing and drizzle over salad',
         'Toss gently and serve immediately',
       ];
     } else if (mealName.contains('Grilled') || mealName.contains('BBQ')) {
       return [
         'Preheat grill to medium-high heat',
         'Season meat with salt, pepper, and desired spices',
         'Oil the grill grates to prevent sticking',
         'Place meat on grill and cook to desired doneness',
         'Let meat rest for 5-10 minutes before slicing',
         'Serve with grilled vegetables or side dishes',
       ];
     } else if (mealName.contains('Pasta')) {
       return [
         'Bring a large pot of salted water to boil',
         'Cook pasta according to package instructions',
         'Meanwhile, prepare sauce and vegetables',
         'Drain pasta, reserving 1 cup of pasta water',
         'Combine pasta with sauce and vegetables',
         'Add pasta water if needed to create desired consistency',
       ];
     } else {
       return [
         'Gather all ingredients and prepare workspace',
         'Follow recipe instructions step by step',
         'Cook ingredients as specified',
         'Combine all components',
         'Plate and garnish as desired',
         'Serve hot and enjoy!',
       ];
     }
   }

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now();
    _generateWeekBuckets();
    _selectCurrentWeek();
  }

  void _generateWeekBuckets() {
    _weekBuckets = [];
    
    // Get first day of month
    final firstDay = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    
    // Find Monday of the week containing first day
    final firstMonday = firstDay.subtract(Duration(days: firstDay.weekday - 1));
    
    // Generate exactly 4 weeks for the month
    for (int weekIndex = 0; weekIndex < 4; weekIndex++) {
      List<DateTime> week = [];
      DateTime weekStart = firstMonday.add(Duration(days: weekIndex * 7));
      
      for (int i = 0; i < 7; i++) {
        week.add(weekStart.add(Duration(days: i)));
      }
      _weekBuckets.add(week);
    }
  }

  void _selectCurrentWeek() {
    final now = DateTime.now();
    if (_selectedMonth.year == now.year && _selectedMonth.month == now.month) {
      // Find which week contains today
      for (int i = 0; i < _weekBuckets.length; i++) {
        final week = _weekBuckets[i];
        if (now.isAfter(week.first.subtract(Duration(days: 1))) && 
            now.isBefore(week.last.add(Duration(days: 1)))) {
          _selectedWeekIndex = i;
          return;
        }
      }
    }
    _selectedWeekIndex = 0;
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
      _generateWeekBuckets();
      _selectCurrentWeek();
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
      _generateWeekBuckets();
      _selectCurrentWeek();
    });
  }

  void _selectWeek(int index) {
    setState(() {
      _selectedWeekIndex = index;
    });
  }
  
  // Method to save user meal selections (for production)
  void _saveMealToPlan(Meal meal, String day) {
    final monthKey = '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}';
    final weekKey = 'week${_selectedWeekIndex + 1}';
    final fullKey = '$monthKey-$weekKey';
    
    // Get current meals for this week
    List<PlanMeal> currentMeals = _monthlyMeals[fullKey] ?? _generateDefaultMealsForWeek();
    
    // Find and update the meal for the specified day
    for (int i = 0; i < currentMeals.length; i++) {
      if (currentMeals[i].day == day) {
        currentMeals[i] = PlanMeal(
          day: day,
          meal: meal,
          completed: false,
          instructions: _generateInstructionsForMeal(meal.name),
        );
        break;
      }
    }
    
    // Save the updated meals
    _monthlyMeals[fullKey] = currentMeals;
    
    // Trigger UI update
    setState(() {});
  }
  
  // Method to toggle meal completion
  void _toggleMealCompletion(PlanMeal planMeal) {
    // Add haptic feedback
    HapticFeedback.lightImpact();
    
    final monthKey = '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}';
    final weekKey = 'week${_selectedWeekIndex + 1}';
    final fullKey = '$monthKey-$weekKey';
    
    // Get current meals for this week
    List<PlanMeal> currentMeals = _monthlyMeals[fullKey] ?? _generateDefaultMealsForWeek();
    
    // Find and update the meal completion status
    for (int i = 0; i < currentMeals.length; i++) {
      if (currentMeals[i].day == planMeal.day && currentMeals[i].meal.id == planMeal.meal.id) {
        currentMeals[i] = PlanMeal(
          day: planMeal.day,
          meal: planMeal.meal,
          completed: !planMeal.completed,
          instructions: planMeal.instructions,
        );
        break;
      }
    }
    
    // Save the updated meals
    _monthlyMeals[fullKey] = currentMeals;
    
    // Trigger UI update
    setState(() {});
  }

  String _getClampedDateRange(List<DateTime> week) {
    final start = week.first;
    final end = week.last;
    
    // If week spans months, clamp to selected month
    final selectedMonth = _selectedMonth.month;
    final selectedYear = _selectedMonth.year;
    
    DateTime clampedStart = start;
    DateTime clampedEnd = end;
    
    if (start.month != selectedMonth) {
      clampedStart = DateTime(selectedYear, selectedMonth, 1);
    }
    if (end.month != selectedMonth) {
      clampedEnd = DateTime(selectedYear, selectedMonth + 1, 0);
    }
    
    return '${DateFormat('MMM d').format(clampedStart)}–${DateFormat('d').format(clampedEnd)}';
  }

  bool _isCurrentWeek() {
    final now = DateTime.now();
    final selectedWeek = _weekBuckets[_selectedWeekIndex];
    return now.isAfter(selectedWeek.first.subtract(Duration(days: 1))) && 
           now.isBefore(selectedWeek.last.add(Duration(days: 1))) &&
           _selectedMonth.year == now.year && 
           _selectedMonth.month == now.month;
  }

  int _getCompletedMeals() {
    return _currentWeekMeals.where((planMeal) => planMeal.completed).length;
  }

  double _getProgressPercentage() {
    return (_getCompletedMeals() / _currentWeekMeals.length) * 100;
  }

  void _showMealDetails(PlanMeal planMeal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                                             // Title and subtitle
                       Text(
                         planMeal.meal.name,
                         style: TextStyle(
                           fontSize: 28,
                           fontWeight: FontWeight.bold,
                           color: Color(0xFF1E293B),
                         ),
                       ),
                       SizedBox(height: 8),
                       Text(
                         '${planMeal.day} • Dinner',
                         style: TextStyle(
                           fontSize: 16,
                           color: Color(0xFF64748B),
                         ),
                       ),
                       SizedBox(height: 24),
                       
                       // Nutrition grid
                       Container(
                         padding: EdgeInsets.all(16),
                         decoration: BoxDecoration(
                           color: Color(0xFFF8FAFC),
                           borderRadius: BorderRadius.circular(12),
                         ),
                         child: Row(
                           children: [
                             Expanded(
                               child: _buildNutritionItem('Calories', '${planMeal.meal.calories}', Color(0xFFF59E0B)),
                             ),
                             Container(
                               width: 1,
                               height: 40,
                               color: Colors.grey[300],
                             ),
                             Expanded(
                               child: _buildNutritionItem('Protein', '${planMeal.meal.protein}g', Color(0xFF8B5CF6)),
                             ),
                             Container(
                               width: 1,
                               height: 40,
                               color: Colors.grey[300],
                             ),
                             Expanded(
                               child: _buildNutritionItem('Prep Time', '${planMeal.meal.prepTime}min', Color(0xFF64748B)),
                             ),
                           ],
                         ),
                       ),
                       SizedBox(height: 24),
                       
                       // Ingredients
                       Text(
                         'Ingredients',
                         style: TextStyle(
                           fontSize: 20,
                           fontWeight: FontWeight.bold,
                           color: Color(0xFF1E293B),
                         ),
                       ),
                       SizedBox(height: 12),
                       ...planMeal.meal.ingredients.map((ingredient) => Padding(
                         padding: EdgeInsets.only(bottom: 8),
                         child: Row(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Container(
                               margin: EdgeInsets.only(top: 8, right: 12),
                               width: 6,
                               height: 6,
                               decoration: BoxDecoration(
                                 color: Color(0xFF8B5CF6),
                                 borderRadius: BorderRadius.circular(3),
                               ),
                             ),
                             Expanded(
                               child: Text(
                                 ingredient,
                                 style: TextStyle(
                                   fontSize: 16,
                                   color: Color(0xFF1E293B),
                                 ),
                               ),
                             ),
                           ],
                         ),
                       )),
                       SizedBox(height: 24),
                       
                       // Instructions
                       Text(
                         'Instructions',
                         style: TextStyle(
                           fontSize: 20,
                           fontWeight: FontWeight.bold,
                           color: Color(0xFF1E293B),
                         ),
                       ),
                       SizedBox(height: 12),
                       ...planMeal.instructions.asMap().entries.map((entry) {
                        final index = entry.key;
                        final instruction = entry.value;
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: EdgeInsets.only(top: 4, right: 16),
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: Color(0xFF8B5CF6),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  instruction,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF1E293B),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      SizedBox(height: 24),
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

  Widget _buildNutritionItem(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final completedMeals = _getCompletedMeals();
    final progressPercentage = _getProgressPercentage();
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Gradient Header
            Container(
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  // Subtle overlay gradient
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.1),
                          Colors.transparent,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Weekly Plan',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Weekly meal rotation',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.calendar_today,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Progress Card
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Week Progress',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              Text(
                                '$completedMeals/7',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF8B5CF6),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: progressPercentage / 100,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '${progressPercentage.round()}% complete',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),
                    
                    // Month Selector
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _previousMonth,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '← Prev',
                              style: TextStyle(
                                color: Color(0xFF8B5CF6),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              DateFormat('MMMM yyyy').format(_selectedMonth),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _nextMonth,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Next →',
                              style: TextStyle(
                                color: Color(0xFF8B5CF6),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    
                    // Week Selector
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _weekBuckets.length,
                        itemBuilder: (context, index) {
                          final week = _weekBuckets[index];
                          final isSelected = index == _selectedWeekIndex;
                          final dateRange = _getClampedDateRange(week);
                          
                          return GestureDetector(
                            onTap: () => _selectWeek(index),
                            child: Container(
                              margin: EdgeInsets.only(right: 12),
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected ? Color(0xFF8B5CF6) : Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: isSelected ? null : Border.all(color: Colors.grey[300]!),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Week ${index + 1}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.white : Color(0xFF1E293B),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    dateRange,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isSelected ? Colors.white.withOpacity(0.9) : Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 20),
                    
                    // Week Info Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isCurrentWeek() ? 'This Week' : 'Week ${_selectedWeekIndex + 1}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          _getClampedDateRange(_weekBuckets[_selectedWeekIndex]),
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    
                                         // Meal List
                     ..._currentWeekMeals.asMap().entries.map((entry) {
                       final index = entry.key;
                       final planMeal = entry.value;
                       
                       return GestureDetector(
                         onTap: () => _showMealDetails(planMeal),
                         child: Container(
                           margin: EdgeInsets.only(bottom: 12),
                           padding: EdgeInsets.all(16),
                           decoration: BoxDecoration(
                             color: Colors.white,
                             borderRadius: BorderRadius.circular(12),
                             boxShadow: [
                               BoxShadow(
                                 color: Colors.black.withOpacity(0.05),
                                 blurRadius: 8,
                                 offset: Offset(0, 2),
                               ),
                             ],
                           ),
                           child: Row(
                             children: [
                               // Day number
                               Container(
                                 width: 48,
                                 height: 48,
                                 decoration: BoxDecoration(
                                   gradient: LinearGradient(
                                     colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                                   ),
                                   borderRadius: BorderRadius.circular(12),
                                 ),
                                 child: Center(
                                   child: Text(
                                     '${index + 1}',
                                     style: TextStyle(
                                       color: Colors.white,
                                       fontSize: 18,
                                       fontWeight: FontWeight.bold,
                                     ),
                                   ),
                                 ),
                               ),
                               SizedBox(width: 16),
                               
                               // Meal info
                               Expanded(
                                 child: Column(
                                   crossAxisAlignment: CrossAxisAlignment.start,
                                   children: [
                                     Text(
                                       planMeal.day,
                                       style: TextStyle(
                                         fontSize: 14,
                                         color: Color(0xFF64748B),
                                       ),
                                     ),
                                     SizedBox(height: 4),
                                     Text(
                                       planMeal.meal.name,
                                       style: TextStyle(
                                         fontSize: 16,
                                         fontWeight: FontWeight.bold,
                                         color: Color(0xFF1E293B),
                                       ),
                                     ),
                                     SizedBox(height: 8),
                                     Row(
                                       children: [
                                         Icon(Icons.local_fire_department, size: 16, color: Color(0xFFF59E0B)),
                                         SizedBox(width: 4),
                                         Text(
                                           '${planMeal.meal.calories} kcal',
                                           style: TextStyle(
                                             fontSize: 14,
                                             color: Color(0xFFF59E0B),
                                           ),
                                         ),
                                         SizedBox(width: 16),
                                         Icon(Icons.fitness_center, size: 16, color: Color(0xFF8B5CF6)),
                                         SizedBox(width: 4),
                                         Text(
                                           '${planMeal.meal.protein}g protein',
                                           style: TextStyle(
                                             fontSize: 14,
                                             color: Color(0xFF8B5CF6),
                                           ),
                                         ),
                                       ],
                                     ),
                                   ],
                                 ),
                               ),
                               
                               // Checkbox for completion
                               GestureDetector(
                                 onTap: () => _toggleMealCompletion(planMeal),
                                 child: Container(
                                   width: 24,
                                   height: 24,
                                   decoration: BoxDecoration(
                                     color: planMeal.completed ? Color(0xFF10B981) : Colors.white,
                                     border: Border.all(
                                       color: planMeal.completed ? Color(0xFF10B981) : Color(0xFFD1D5DB),
                                       width: 2,
                                     ),
                                     borderRadius: BorderRadius.circular(6),
                                   ),
                                   child: planMeal.completed
                                       ? Icon(
                                           Icons.check,
                                           size: 16,
                                           color: Colors.white,
                                         )
                                       : null,
                                 ),
                               ),
                             ],
                           ),
                         ),
                       );
                     }),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

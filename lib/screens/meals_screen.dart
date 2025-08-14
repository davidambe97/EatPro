import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/meal.dart';
import '../widgets/meal_card.dart';
import '../widgets/gradient_button.dart';

class MealsScreen extends StatefulWidget {
  final List<Meal> meals;
  final Function(Meal) onMealAdded;

  const MealsScreen({
    super.key,
    required this.meals,
    required this.onMealAdded,
  });

  @override
  _MealsScreenState createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  List<Meal> filteredMeals = [];
  String searchQuery = '';
  String selectedTag = 'All';

  final List<String> availableTags = [
    'All',
    'High Protein',
    'Quick Prep',
    'Breakfast',
    'Carbs',
    'Protein',
    'Snack',
    'Omega-3',
    'Complete Meal',
  ];

  @override
  void initState() {
    super.initState();
    filteredMeals = List.from(widget.meals);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchAndFilters(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await Future.delayed(Duration(seconds: 1));
                },
                child: filteredMeals.isEmpty
                    ? _buildEmptyState()
                    : _buildMealsList(),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMealDialog,
        backgroundColor: Color(0xFF3B82F6),
        icon: Icon(Icons.add, color: Colors.white),
        label: Text(
          'Add Meal',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFEC4899),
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
              Text(
                'Meal Bank',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.restaurant,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '${filteredMeals.length} meals available',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Search bar
          TextField(
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search meals...',
              prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          SizedBox(height: 16),
          // Tag filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: availableTags.map((tag) => Padding(
                padding: EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(tag),
                  selected: selectedTag == tag,
                  onSelected: (selected) => _onTagSelected(tag),
                  selectedColor: Color(0xFF3B82F6).withOpacity(0.2),
                  checkmarkColor: Color(0xFF3B82F6),
                  labelStyle: TextStyle(
                    color: selectedTag == tag ? Color(0xFF3B82F6) : Colors.grey[700],
                    fontWeight: selectedTag == tag ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealsList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 8),
      itemCount: filteredMeals.length,
      itemBuilder: (context, index) {
        final meal = filteredMeals[index];
        return MealCard(
          meal: meal,
          onTap: () => _showMealDetails(meal),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.restaurant_outlined,
              size: 60,
              color: Colors.grey[400],
            ),
          ),
          SizedBox(height: 24),
          Text(
            'No meals found',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 16,
            ),
          ),
          SizedBox(height: 24),
          GradientButton(
            text: 'Add Your First Meal',
            onPressed: _showAddMealDialog,
            gradientColors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
            icon: Icons.add,
          ),
        ],
      ),
    );
  }

  void _onSearchChanged(String query) {
    setState(() {
      searchQuery = query;
      _filterMeals();
    });
  }

  void _onTagSelected(String tag) {
    setState(() {
      selectedTag = tag;
      _filterMeals();
    });
  }

  void _filterMeals() {
    filteredMeals = widget.meals.where((meal) {
      bool matchesSearch = meal.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
                          meal.ingredients.any((ingredient) => 
                              ingredient.toLowerCase().contains(searchQuery.toLowerCase()));
      
      bool matchesTag = selectedTag == 'All' || meal.tags.contains(selectedTag);
      
      return matchesSearch && matchesTag;
    }).toList();
  }

  void _showMealDetails(Meal meal) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildMealDetailsSheet(meal),
    );
  }

  Widget _buildMealDetailsSheet(Meal meal) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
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
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Meal header
                  Row(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFF3B82F6).withOpacity(0.1),
                              Color(0xFF8B5CF6).withOpacity(0.1),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Text(meal.emoji, style: TextStyle(fontSize: 40)),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meal.name,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.star, color: Colors.amber, size: 20),
                                Text(
                                  ' ${meal.rating}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 16),
                                Icon(Icons.access_time, color: Colors.grey[600], size: 20),
                                Text(
                                  ' ${meal.prepTime} min',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  
                  // Nutrition info
                  Text(
                    'Nutrition',
                    style: Theme.of(context).textTheme.titleLarge,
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
                  
                  // Tags
                  Text(
                    'Tags',
                    style: Theme.of(context).textTheme.titleLarge,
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
                  
                  // Ingredients
                  Text(
                    'Ingredients',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: 12),
                  ...meal.ingredients.map((ingredient) => Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 8, color: Color(0xFF3B82F6)),
                        SizedBox(width: 12),
                        Text(
                          ingredient,
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  )),
                  SizedBox(height: 24),
                  
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: GradientButton(
                          text: 'Add to Plan',
                          onPressed: () {
                            Navigator.pop(context);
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

  void _showAddMealDialog() {
    HapticFeedback.lightImpact();
    
    final _formKey = GlobalKey<FormState>();
    final _nameController = TextEditingController();
    final _caloriesController = TextEditingController();
    final _proteinController = TextEditingController();
    final _prepTimeController = TextEditingController();
    final _ingredientsController = TextEditingController();
    String _selectedEmoji = '🍽️';
    List<String> _selectedTags = [];
    
    final List<String> availableTags = [
      'High Protein',
      'Quick Prep',
      'Breakfast',
      'Lunch',
      'Dinner',
      'Snack',
      'Vegetarian',
      'Vegan',
      'Gluten Free',
      'Low Carb',
      'Keto',
      'Paleo',
    ];
    
    final List<String> emojiOptions = [
      '🍽️', '🍲', '🍝', '🥞', '🥣', '🥗', '🍳', '🥩', '🐟', '🍗', '🥪', '🥙',
      '🌮', '🍕', '🍔', '🥟', '🍜', '🍚', '🍛', '🥘', '🍖', '🥓', '🍤', '🥚'
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          child: Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
            child: AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.add_circle, color: Color(0xFF3B82F6)),
                  SizedBox(width: 8),
                  Text('Add New Meal'),
                ],
              ),
              content: Container(
                width: double.maxFinite,
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Emoji Selection
                        Text('Choose an emoji:', style: TextStyle(fontWeight: FontWeight.w600)),
                        SizedBox(height: 8),
                        Container(
                          height: 60,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: emojiOptions.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () {
                                  setDialogState(() {
                                    _selectedEmoji = emojiOptions[index];
                                  });
                                },
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  margin: EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: _selectedEmoji == emojiOptions[index]
                                        ? Color(0xFF3B82F6).withOpacity(0.2)
                                        : Colors.grey.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _selectedEmoji == emojiOptions[index]
                                          ? Color(0xFF3B82F6)
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      emojiOptions[index],
                                      style: TextStyle(fontSize: 24),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 16),
                        
                        // Meal Name
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Meal Name *',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            prefixIcon: Icon(Icons.restaurant),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a meal name';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        
                        // Nutrition Info Row
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _caloriesController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Calories *',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  prefixIcon: Icon(Icons.local_fire_department),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  if (int.tryParse(value) == null) {
                                    return 'Invalid';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _proteinController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Protein (g) *',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  prefixIcon: Icon(Icons.fitness_center),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  if (int.tryParse(value) == null) {
                                    return 'Invalid';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        
                        // Prep Time
                        TextFormField(
                          controller: _prepTimeController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Prep Time (minutes) *',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            prefixIcon: Icon(Icons.timer),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter prep time';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Please enter a valid number';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        
                        // Ingredients
                        TextFormField(
                          controller: _ingredientsController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Ingredients (comma separated) *',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            prefixIcon: Icon(Icons.list),
                            hintText: 'e.g., Chicken breast, Quinoa, Mixed vegetables',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter ingredients';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        
                        // Tags Selection
                        Text('Tags:', style: TextStyle(fontWeight: FontWeight.w600)),
                        SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: availableTags.map((tag) {
                            bool isSelected = _selectedTags.contains(tag);
                            return FilterChip(
                              label: Text(tag),
                              selected: isSelected,
                              onSelected: (selected) {
                                setDialogState(() {
                                  if (selected) {
                                    _selectedTags.add(tag);
                                  } else {
                                    _selectedTags.remove(tag);
                                  }
                                });
                              },
                              selectedColor: Color(0xFF3B82F6).withOpacity(0.2),
                              checkmarkColor: Color(0xFF3B82F6),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // Create new meal
                      final newMeal = Meal(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        name: _nameController.text.trim(),
                        calories: int.parse(_caloriesController.text),
                        protein: int.parse(_proteinController.text),
                        prepTime: int.parse(_prepTimeController.text),
                        tags: _selectedTags,
                        emoji: _selectedEmoji,
                        rating: 0.0,
                        ingredients: _ingredientsController.text
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList(),
                      );
                      
                      // Add meal to list
                      widget.onMealAdded(newMeal);
                      
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${newMeal.name} added successfully!'),
                          backgroundColor: Color(0xFF10B981),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Add Meal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

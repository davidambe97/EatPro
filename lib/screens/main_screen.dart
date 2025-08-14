import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import '../services/firebase_service.dart';
import '../services/preference_service.dart';
import '../models/user_profile.dart';
import '../models/meal.dart';
import '../models/shopping_item.dart';
import 'home_screen.dart';
import 'meals_screen.dart';
import 'plan_screen.dart';
import 'shopping_screen.dart';
import 'profile_screen.dart';
import 'onboarding_screen.dart';
// import 'auth/auth_wrapper.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late UserProfile userProfile;
  late String selectedFrequency;
  late List<Meal> meals;
  late List<ShoppingItem> shoppingList;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Load user profile from local storage (no Firebase)
      final profile = await PreferenceService.getUserProfile();
      if (profile != null) {
        userProfile = profile;
      } else {
        // Default profile
        userProfile = UserProfile(
          currentWeight: 75.0,
          targetWeight: 80.0,
          timeframe: '12 weeks',
          dailyCalories: 2500,
          dailyProtein: 180,
          currentCalories: 0,
          currentProtein: 0,
        );
      }

      // Load other data
      selectedFrequency = await PreferenceService.getMealFrequency();
      meals = await PreferenceService.getSavedMeals();
      shoppingList = await PreferenceService.getShoppingList();

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data: $e');
      // Set default values
      userProfile = UserProfile(
        currentWeight: 75.0,
        targetWeight: 80.0,
        timeframe: '12 weeks',
        dailyCalories: 2500,
        dailyProtein: 180,
        currentCalories: 0,
        currentProtein: 0,
      );
      selectedFrequency = 'weekly';
      meals = [];
      shoppingList = [];

      setState(() {
        _isLoading = false;
      });
    }
  }

  void _updateFrequency(String frequency) async {
    setState(() {
      selectedFrequency = frequency;
    });
    await PreferenceService.saveMealFrequency(frequency);
  }

  void _updateCalories(int calories) async {
    setState(() {
      userProfile = userProfile.copyWith(currentCalories: calories);
    });
    
    // Save to local storage instead of Firebase
    await PreferenceService.saveUserProfile(userProfile);
  }

  void _updateProtein(int protein) async {
    setState(() {
      userProfile = userProfile.copyWith(currentProtein: protein);
    });
    
    // Save to local storage instead of Firebase
    await PreferenceService.saveUserProfile(userProfile);
  }

  void _addMeal(Meal meal) async {
    setState(() {
      meals.add(meal);
    });
    await PreferenceService.saveMeals(meals);
    
    // Firebase functionality commented out
    // final user = FirebaseService.currentUser;
    // if (user != null) {
    //   await FirebaseService.addMeal(meal, user.uid);
    // }
  }

  void _addMealToPlan(Meal meal) {
    // TODO: Implement meal plan functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${meal.name} added to plan!')),
    );
  }

  void _addIngredientsToShopping(List<String> ingredients) {
    final newItems = ingredients.map((ingredient) => ShoppingItem(
      item: ingredient,
      category: 'Other',
      checked: false,
    )).toList();
    
    setState(() {
      shoppingList.addAll(newItems);
    });
    PreferenceService.saveShoppingList(shoppingList);
    
    // Firebase functionality commented out
    // final user = FirebaseService.currentUser;
    // if (user != null) {
    //   FirebaseService.updateShoppingList(user.uid, shoppingList);
    // }
  }

  void _navigateToMeals() {
    setState(() {
      _currentIndex = 1;
    });
  }

  void _navigateToPlan() {
    setState(() {
      _currentIndex = 2;
    });
  }

  void _addShoppingItem(ShoppingItem item) {
    setState(() {
      shoppingList.add(item);
    });
    PreferenceService.saveShoppingList(shoppingList);
    
    // Firebase functionality commented out
    // final user = FirebaseService.currentUser;
    // if (user != null) {
    //   FirebaseService.updateShoppingList(user.uid, shoppingList);
    // }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
          ),
        ),
      );
    }

    final List<Widget> screens = [
      HomeScreen(
        userProfile: userProfile,
        selectedFrequency: selectedFrequency,
        onFrequencyChanged: _updateFrequency,
        onCaloriesUpdated: _updateCalories,
        onProteinUpdated: _updateProtein,
        onMealAdded: _addMeal,
        onMealAddedToPlan: _addMealToPlan,
        onIngredientsAddedToShopping: _addIngredientsToShopping,
        onNavigateToMeals: _navigateToMeals,
        onNavigateToPlan: _navigateToPlan,
      ),
      MealsScreen(
        meals: meals,
        onMealAdded: _addMeal,
      ),
      PlanScreen(
        meals: meals,
        selectedFrequency: selectedFrequency,
      ),
      ShoppingScreen(
        shoppingList: shoppingList,
        onItemAdded: _addShoppingItem,
        onItemToggled: (index) {
          setState(() {
            shoppingList[index] = shoppingList[index].copyWith(
              checked: !shoppingList[index].checked,
            );
          });
          PreferenceService.saveShoppingList(shoppingList);
          
          // Firebase functionality commented out
          // final user = FirebaseService.currentUser;
          // if (user != null) {
          //   FirebaseService.updateShoppingList(user.uid, shoppingList);
          // }
        },
      ),
      ProfileScreen(
        userProfile: userProfile,
        onProfileUpdated: (updatedProfile) async {
          setState(() {
            userProfile = updatedProfile;
          });
          
          // Save to local storage instead of Firebase
          await PreferenceService.saveUserProfile(updatedProfile);
        },
      ),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Color(0xFF3B82F6),
        unselectedItemColor: Colors.grey[600],
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_outlined),
            activeIcon: Icon(Icons.restaurant),
            label: 'Meals',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Plan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: 'Shopping',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

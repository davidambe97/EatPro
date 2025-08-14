import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/user_profile.dart';
import '../models/meal.dart';
import '../models/shopping_item.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Authentication Methods
  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  static Future<UserCredential> signUpWithEmailAndPassword(
    String email, 
    String password,
    UserProfile profile,
  ) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user profile in Firestore
      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
        'profile': {
          'displayName': profile.displayName,
          'currentWeight': profile.currentWeight,
          'targetWeight': profile.targetWeight,
          'timeframe': profile.timeframe,
          'dailyCalories': profile.dailyCalories,
          'dailyProtein': profile.dailyProtein,
          'profileImagePath': profile.profileImagePath,
          'selectedAvatar': profile.selectedAvatar,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        'progress': {
          'currentCalories': profile.currentCalories,
          'currentProtein': profile.currentProtein,
          'weightHistory': [],
          'lastUpdated': FieldValue.serverTimestamp(),
        },
        'preferences': {
          'mealFrequency': 'weekly',
          'notifications': {
            'mealReminders': true,
            'shoppingReminders': true,
            'reminderTime': '18:00',
          },
          'theme': 'light',
        },
      });

      return userCredential;
    } catch (e) {
      throw Exception('Failed to create account: $e');
    }
  }

  static Future<UserCredential> signInWithEmailAndPassword(
    String email, 
    String password,
  ) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw Exception('Failed to sign in: $e');
    }
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  static Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // User Profile Methods
  static Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data()!;
        final profile = data['profile'] as Map<String, dynamic>;
        final progress = data['progress'] as Map<String, dynamic>;
        
        return UserProfile(
          displayName: profile['displayName'] ?? 'Fitness Enthusiast',
          currentWeight: (profile['currentWeight'] ?? 0.0).toDouble(),
          targetWeight: (profile['targetWeight'] ?? 0.0).toDouble(),
          timeframe: profile['timeframe'] ?? '',
          dailyCalories: profile['dailyCalories'] ?? 0,
          dailyProtein: profile['dailyProtein'] ?? 0,
          currentCalories: progress['currentCalories'] ?? 0,
          currentProtein: progress['currentProtein'] ?? 0,
          profileImagePath: profile['profileImagePath'],
          selectedAvatar: profile['selectedAvatar'],
        );
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  static Future<void> updateUserProfile(String userId, UserProfile profile) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'profile': {
          'displayName': profile.displayName,
          'currentWeight': profile.currentWeight,
          'targetWeight': profile.targetWeight,
          'timeframe': profile.timeframe,
          'dailyCalories': profile.dailyCalories,
          'dailyProtein': profile.dailyProtein,
          'profileImagePath': profile.profileImagePath,
          'selectedAvatar': profile.selectedAvatar,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        'progress': {
          'currentCalories': profile.currentCalories,
          'currentProtein': profile.currentProtein,
          'lastUpdated': FieldValue.serverTimestamp(),
        },
      });
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  // Meals Methods
  static Future<List<Meal>> getMeals() async {
    try {
      final querySnapshot = await _firestore
          .collection('meals')
          .where('isPublic', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return Meal(
          id: doc.id,
          name: data['name'] ?? '',
          calories: data['calories'] ?? 0,
          protein: data['protein'] ?? 0,
          prepTime: data['prepTime'] ?? 0,
          tags: List<String>.from(data['tags'] ?? []),
          emoji: data['emoji'] ?? '🍽️',
          rating: (data['rating'] ?? 0.0).toDouble(),
          ingredients: List<String>.from(data['ingredients'] ?? []),
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to get meals: $e');
    }
  }

  static Future<void> addMeal(Meal meal, String userId) async {
    try {
      await _firestore.collection('meals').add({
        'name': meal.name,
        'calories': meal.calories,
        'protein': meal.protein,
        'prepTime': meal.prepTime,
        'tags': meal.tags,
        'emoji': meal.emoji,
        'rating': meal.rating,
        'ingredients': meal.ingredients,
        'createdBy': userId,
        'isPublic': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add meal: $e');
    }
  }

  // Shopping List Methods
  static Future<List<ShoppingItem>> getShoppingList(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('shopping_lists')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final data = querySnapshot.docs.first.data();
        final items = data['items'] as List<dynamic>;
        return items.map((item) => ShoppingItem(
          item: item['item'] ?? '',
          category: item['category'] ?? 'Other',
          checked: item['checked'] ?? false,
        )).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to get shopping list: $e');
    }
  }

  static Future<void> updateShoppingList(String userId, List<ShoppingItem> items) async {
    try {
      final querySnapshot = await _firestore
          .collection('shopping_lists')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      final itemsData = items.map((item) => {
        'item': item.item,
        'category': item.category,
        'checked': item.checked,
        'addedAt': FieldValue.serverTimestamp(),
      }).toList();

      if (querySnapshot.docs.isNotEmpty) {
        // Update existing list
        await querySnapshot.docs.first.reference.update({
          'items': itemsData,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Create new list
        await _firestore.collection('shopping_lists').add({
          'userId': userId,
          'name': 'Shopping List',
          'items': itemsData,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw Exception('Failed to update shopping list: $e');
    }
  }

  // Cloud Storage Methods
  static Future<String> uploadProfileImage(File imageFile, String userId) async {
    try {
      final ref = _storage.ref().child('profile_images/$userId.jpg');
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload profile image: $e');
    }
  }

  static Future<String> uploadMealImage(File imageFile, String mealId) async {
    try {
      final ref = _storage.ref().child('meal_images/$mealId.jpg');
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload meal image: $e');
    }
  }

  static Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }

  // Progress Tracking Methods
  static Future<void> logProgress(String userId, {
    required int calories,
    required int protein,
    double? weight,
    String? notes,
  }) async {
    try {
      await _firestore.collection('progress_logs').add({
        'userId': userId,
        'date': DateTime.now().toIso8601String().split('T')[0],
        'calories': calories,
        'protein': protein,
        'weight': weight,
        'notes': notes,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update current progress in user document
      await _firestore.collection('users').doc(userId).update({
        'progress.currentCalories': calories,
        'progress.currentProtein': protein,
        'progress.lastUpdated': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to log progress: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getProgressHistory(String userId, int days) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));
      final querySnapshot = await _firestore
          .collection('progress_logs')
          .where('userId', isEqualTo: userId)
          .where('createdAt', isGreaterThanOrEqualTo: startDate)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      throw Exception('Failed to get progress history: $e');
    }
  }
}

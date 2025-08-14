import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../models/user_profile.dart';
import '../services/preference_service.dart';
import '../services/nutrition_calculator.dart';
import '../widgets/gradient_button.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  final UserProfile userProfile;
  final Function(UserProfile) onProfileUpdated;

  const ProfileScreen({
    super.key,
    required this.userProfile,
    required this.onProfileUpdated,
  });

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserProfile userProfile;

  @override
  void initState() {
    super.initState();
    userProfile = widget.userProfile;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(Duration(seconds: 1));
          },
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                _buildHeader(),
                SizedBox(height: 24),
                _buildStatsGrid(),
                SizedBox(height: 24),
                _buildGoalTracking(),
                SizedBox(height: 24),
                _buildSettings(),
                SizedBox(height: 100), // Bottom padding
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF3B82F6),
            Color(0xFF8B5CF6),
            Color(0xFFEC4899),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          // Profile picture
          GestureDetector(
            onTap: () => _showProfilePictureDialog(),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: userProfile.profileImagePath != null
                  ? ClipOval(
                      child: Image.file(
                        File(userProfile.profileImagePath!),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(),
                      ),
                    )
                  : userProfile.selectedAvatar != null
                      ? Center(
                          child: Text(
                            userProfile.selectedAvatar!,
                            style: TextStyle(fontSize: 50),
                          ),
                        )
                      : _buildDefaultAvatar(),
            ),
          ),
          SizedBox(height: 16),
          // User name
          Text(
            userProfile.displayName,
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Member since 2024',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 16),
          // Quick stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildQuickStat('Current', '${userProfile.currentWeight}kg', Icons.monitor_weight),
              _buildQuickStat('Target', '${userProfile.targetWeight}kg', Icons.flag),
              _buildQuickStat('Timeframe', userProfile.timeframe, Icons.schedule),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Stats',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            // FIX: make tiles taller (smaller ratio => more height).
            // 1.4 was making each tile too short, causing child overflow.
            childAspectRatio: 0.95,
            children: [
              _buildStatCard(
                'Weight Progress',
                '${userProfile.currentWeight}kg',
                '${userProfile.targetWeight}kg',
                userProfile.weightProgress,
                Color(0xFF3B82F6),
                Icons.monitor_weight,
              ),
              _buildStatCard(
                'Calories Today',
                '${userProfile.currentCalories}',
                '${userProfile.dailyCalories}',
                userProfile.caloriesProgress,
                Color(0xFFF97316),
                Icons.local_fire_department,
              ),
              _buildStatCard(
                'Protein Today',
                '${userProfile.currentProtein}g',
                '${userProfile.dailyProtein}g',
                userProfile.proteinProgress,
                Color(0xFF8B5CF6),
                Icons.fitness_center,
              ),
              _buildStatCard(
                'Days Active',
                '7',
                '7',
                1.0,
                Color(0xFF10B981),
                Icons.calendar_today,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String current, String target, double progress, Color color, IconData icon) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          // FIX: avoid Spacer in a tight Grid tile; distribute space safely.
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.max,
          children: [
            // Header row with icon and percentage
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),

            // Title
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 4),

            // Current value
            Text(
              current,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            // Target value
            Text(
              'of $target',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            // FIX: remove Spacer() that caused overflow in tight constraints.
            // SizedBox(height: 12) to keep some breathing room.
            SizedBox(height: 12),

            // Progress bar
            LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalTracking() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Goal Tracking',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: 16),
          Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.flag, color: Color(0xFF3B82F6), size: 24),
                      SizedBox(width: 12),
                      Text(
                        'Weight Goal',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Current Weight',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${userProfile.currentWeight} kg',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward, color: Colors.grey[400]),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Target Weight',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${userProfile.targetWeight} kg',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF3B82F6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: userProfile.weightProgress,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
                    minHeight: 8,
                  ),
                  SizedBox(height: 8),
                  Text(
                    '${(userProfile.weightProgress * 100).toInt()}% of your goal achieved',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettings() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _buildSettingTile(
                  icon: Icons.edit,
                  title: 'Edit Profile',
                  subtitle: 'Update your personal information',
                  onTap: () => _showEditProfileDialog(),
                ),
                Divider(height: 1, indent: 56),
                _buildSettingTile(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  subtitle: 'Manage your notification preferences',
                  onTap: () => _showNotificationSettings(),
                ),
                Divider(height: 1, indent: 56),
                _buildSettingTile(
                  icon: Icons.palette,
                  title: 'Appearance',
                  subtitle: 'Customize your app theme',
                  onTap: () => _showAppearanceSettings(),
                ),
                Divider(height: 1, indent: 56),
                _buildSettingTile(
                  icon: Icons.help,
                  title: 'Help & Support',
                  subtitle: 'Get help and contact support',
                  onTap: () => _showHelpSupport(),
                ),
                Divider(height: 1, indent: 56),
                _buildSettingTile(
                  icon: Icons.info,
                  title: 'About',
                  subtitle: 'App version and information',
                  onTap: () => _showAboutDialog(),
                ),
              ],
            ),
          ),
          SizedBox(height: 24),
          GradientButton(
            text: 'Export Data',
            onPressed: _exportData,
            gradientColors: [Color(0xFF10B981), Color(0xFF14B8A6)],
            icon: Icons.download,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Color(0xFF3B82F6).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Color(0xFF3B82F6), size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 14,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
      onTap: onTap,
    );
  }

  void _showEditProfileDialog() {
    HapticFeedback.lightImpact();
    
    final _formKey = GlobalKey<FormState>();
    final _displayNameController = TextEditingController(text: userProfile.displayName);
    final _currentWeightController = TextEditingController(text: userProfile.currentWeight.toString());
    final _targetWeightController = TextEditingController(text: userProfile.targetWeight.toString());
    final _timeframeController = TextEditingController(text: userProfile.timeframe);
    final _dailyCaloriesController = TextEditingController(text: userProfile.dailyCalories.toString());
    final _dailyProteinController = TextEditingController(text: userProfile.dailyProtein.toString());
    
    String _selectedTimeframe = userProfile.timeframe;
    String _selectedActivityLevel = 'moderate';
    String _selectedGender = 'male';
    String _selectedGoal = 'maintain';
    
    final List<String> timeframeOptions = [
      '4 weeks',
      '8 weeks', 
      '12 weeks',
      '16 weeks',
      '20 weeks',
      '24 weeks',
    ];
    
    final List<String> activityLevels = [
      'sedentary',
      'light',
      'moderate', 
      'active',
      'very_active',
    ];
    
    final List<String> genders = ['male', 'female'];
    final List<String> goals = ['bulk', 'maintain', 'cut'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          child: Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
            child: AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.edit, color: Color(0xFF3B82F6)),
                  SizedBox(width: 8),
                  Text('Edit Profile'),
                ],
              ),
              content: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Display Name
                      TextFormField(
                        controller: _displayNameController,
                        decoration: InputDecoration(
                          labelText: 'Display Name *',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a display name';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      
                      // Current Weight
                      TextFormField(
                        controller: _currentWeightController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Current Weight (kg) *',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          prefixIcon: Icon(Icons.monitor_weight),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter current weight';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      
                      // Target Weight
                      TextFormField(
                        controller: _targetWeightController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Target Weight (kg) *',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          prefixIcon: Icon(Icons.track_changes),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter target weight';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      
                      // Timeframe
                      Text('Timeframe:', style: TextStyle(fontWeight: FontWeight.w600)),
                      SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        child: DropdownButtonFormField<String>(
                          value: _selectedTimeframe,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          items: timeframeOptions.map((timeframe) {
                            return DropdownMenuItem(
                              value: timeframe,
                              child: Text(timeframe),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                _selectedTimeframe = value;
                              });
                            }
                          },
                        ),
                      ),
                      SizedBox(height: 16),
                      
                      // Activity Level
                      Text('Activity Level:', style: TextStyle(fontWeight: FontWeight.w600)),
                      SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        child: DropdownButtonFormField<String>(
                          value: _selectedActivityLevel,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            prefixIcon: Icon(Icons.fitness_center),
                          ),
                          items: activityLevels.map((level) {
                            return DropdownMenuItem(
                              value: level,
                              child: Text(level.replaceAll('_', ' ').toUpperCase()),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                _selectedActivityLevel = value;
                              });
                            }
                          },
                        ),
                      ),
                      SizedBox(height: 16),
                      
                      // Gender
                      Text('Gender:', style: TextStyle(fontWeight: FontWeight.w600)),
                      SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        child: DropdownButtonFormField<String>(
                          value: _selectedGender,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            prefixIcon: Icon(Icons.person),
                          ),
                          items: genders.map((gender) {
                            return DropdownMenuItem(
                              value: gender,
                              child: Text(gender.toUpperCase()),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                _selectedGender = value;
                              });
                            }
                          },
                        ),
                      ),
                      SizedBox(height: 16),
                      
                      // Goal
                      Text('Goal:', style: TextStyle(fontWeight: FontWeight.w600)),
                      SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        child: DropdownButtonFormField<String>(
                          value: _selectedGoal,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            prefixIcon: Icon(Icons.flag),
                          ),
                          items: goals.map((goal) {
                            return DropdownMenuItem(
                              value: goal,
                              child: Text(goal.toUpperCase()),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                _selectedGoal = value;
                              });
                            }
                          },
                        ),
                      ),
                      SizedBox(height: 16),
                      
                      // Calculate button
                      ElevatedButton.icon(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            final currentWeight = double.parse(_currentWeightController.text);
                            final targetWeight = double.parse(_targetWeightController.text);
                            
                            // Calculate new nutrition goals
                            final dailyCalories = NutritionCalculator.calculateDailyCalories(
                              currentWeight: currentWeight,
                              targetWeight: targetWeight,
                              timeframe: _selectedTimeframe,
                              activityLevel: _selectedActivityLevel,
                              gender: _selectedGender,
                            );
                            
                            final dailyProtein = NutritionCalculator.calculateDailyProtein(
                              weight: currentWeight,
                              activityLevel: _selectedActivityLevel,
                              goal: _selectedGoal,
                            );
                            
                            setDialogState(() {
                              _dailyCaloriesController.text = dailyCalories.toString();
                              _dailyProteinController.text = dailyProtein.toString();
                            });
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Nutrition goals calculated!'),
                                backgroundColor: Color(0xFF10B981),
                              ),
                            );
                          }
                        },
                        icon: Icon(Icons.calculate),
                        label: Text('Calculate Nutrition Goals'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF8B5CF6),
                          foregroundColor: Colors.white,
                        ),
                      ),
                      SizedBox(height: 16),
                      
                      // Daily Calories
                      TextFormField(
                        controller: _dailyCaloriesController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Daily Calories *',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          prefixIcon: Icon(Icons.local_fire_department),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter daily calories';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      
                      // Daily Protein
                      TextFormField(
                        controller: _dailyProteinController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Daily Protein (g) *',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          prefixIcon: Icon(Icons.fitness_center),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter daily protein';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                    ],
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
                      // Create updated profile
                      final updatedProfile = UserProfile(
                        displayName: _displayNameController.text,
                        currentWeight: double.parse(_currentWeightController.text),
                        targetWeight: double.parse(_targetWeightController.text),
                        timeframe: _selectedTimeframe,
                        dailyCalories: int.parse(_dailyCaloriesController.text),
                        dailyProtein: int.parse(_dailyProteinController.text),
                        currentCalories: userProfile.currentCalories,
                        currentProtein: userProfile.currentProtein,
                      );
                      
                      // Update profile
                      widget.onProfileUpdated(updatedProfile);
                      
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Profile updated successfully!'),
                          backgroundColor: Color(0xFF10B981),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showNotificationSettings() {
    HapticFeedback.lightImpact();
    
    bool _mealReminders = true;
    bool _shoppingReminders = true;
    bool _progressReminders = true;
    bool _weeklyReports = false;
    String _reminderTime = '18:00';
    
    final List<String> timeOptions = [
      '06:00', '07:00', '08:00', '09:00', '10:00', '11:00', '12:00',
      '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00',
      '20:00', '21:00', '22:00'
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.notifications, color: Color(0xFF8B5CF6)),
              SizedBox(width: 8),
              Text('Notification Settings'),
            ],
          ),
          // FIX: make dialog content scrollable to avoid overflow.
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.7,
              maxWidth: MediaQuery.of(context).size.width * 0.9,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Meal Reminders
                  SwitchListTile(
                    title: Text('Meal Reminders'),
                    subtitle: Text('Get reminded about your planned meals'),
                    value: _mealReminders,
                    onChanged: (value) {
                      setDialogState(() {
                        _mealReminders = value;
                      });
                    },
                    activeColor: Color(0xFF8B5CF6),
                  ),
                  
                  // Shopping Reminders
                  SwitchListTile(
                    title: Text('Shopping Reminders'),
                    subtitle: Text('Reminders to check your shopping list'),
                    value: _shoppingReminders,
                    onChanged: (value) {
                      setDialogState(() {
                        _shoppingReminders = value;
                      });
                    },
                    activeColor: Color(0xFF8B5CF6),
                  ),
                  
                  // Progress Reminders
                  SwitchListTile(
                    title: Text('Progress Reminders'),
                    subtitle: Text('Daily reminders to log your progress'),
                    value: _progressReminders,
                    onChanged: (value) {
                      setDialogState(() {
                        _progressReminders = value;
                      });
                    },
                    activeColor: Color(0xFF8B5CF6),
                  ),
                  
                  // Weekly Reports
                  SwitchListTile(
                    title: Text('Weekly Reports'),
                    subtitle: Text('Receive weekly progress summaries'),
                    value: _weeklyReports,
                    onChanged: (value) {
                      setDialogState(() {
                        _weeklyReports = value;
                      });
                    },
                    activeColor: Color(0xFF8B5CF6),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Reminder Time
                  Text('Reminder Time:', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    child: DropdownButtonFormField<String>(
                      value: _reminderTime,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.access_time),
                      ),
                      items: timeOptions.map((time) {
                        return DropdownMenuItem(
                          value: time,
                          child: Text(time),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            _reminderTime = value;
                          });
                        }
                      },
                    ),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Info text
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFF8B5CF6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Color(0xFF8B5CF6).withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Color(0xFF8B5CF6), size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Notifications will be sent at the selected time when enabled.',
                            style: TextStyle(
                              color: Color(0xFF8B5CF6),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
                // Save notification settings
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Notification settings saved!'),
                    backgroundColor: Color(0xFF8B5CF6),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF8B5CF6),
                foregroundColor: Colors.white,
              ),
              child: Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAppearanceSettings() {
    HapticFeedback.lightImpact();
    
    String _selectedTheme = 'light';
    String _selectedAccentColor = 'blue';
    bool _useSystemTheme = false;
    
    final List<String> themeOptions = ['light', 'dark', 'system'];
    final List<Map<String, dynamic>> accentColors = [
      {'name': 'Blue', 'value': 'blue', 'color': Color(0xFF3B82F6)},
      {'name': 'Purple', 'value': 'purple', 'color': Color(0xFF8B5CF6)},
      {'name': 'Pink', 'value': 'pink', 'color': Color(0xFFEC4899)},
      {'name': 'Green', 'value': 'green', 'color': Color(0xFF10B981)},
      {'name': 'Orange', 'value': 'orange', 'color': Color(0xFFF97316)},
      {'name': 'Teal', 'value': 'teal', 'color': Color(0xFF14B8A6)},
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.palette, color: Color(0xFFEC4899)),
              SizedBox(width: 8),
              Text('Appearance Settings'),
            ],
          ),
          // FIX: scrollable + constrained dialog content
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.7,
              maxWidth: MediaQuery.of(context).size.width * 0.9,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Theme Selection
                  Text('Theme:', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    child: DropdownButtonFormField<String>(
                      value: _selectedTheme,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.brightness_6),
                      ),
                      items: themeOptions.map((theme) {
                        return DropdownMenuItem(
                          value: theme,
                          child: Text(theme.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            _selectedTheme = value;
                            _useSystemTheme = value == 'system';
                          });
                        }
                      },
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  // System Theme Toggle
                  if (_useSystemTheme)
                    SwitchListTile(
                      title: Text('Follow System Theme'),
                      subtitle: Text('Automatically switch based on system settings'),
                      value: _useSystemTheme,
                      onChanged: (value) {
                        setDialogState(() {
                          _useSystemTheme = value;
                        });
                      },
                      activeColor: Color(0xFFEC4899),
                    ),
                  SizedBox(height: 16),
                  
                  // Accent Color Selection
                  Text('Accent Color:', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: accentColors.map((accent) {
                      bool isSelected = _selectedAccentColor == accent['value'];
                      return GestureDetector(
                        onTap: () {
                          setDialogState(() {
                            _selectedAccentColor = accent['value'];
                          });
                        },
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: accent['color'],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.black : Colors.transparent,
                              width: 3,
                            ),
                            boxShadow: isSelected ? [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ] : null,
                          ),
                          child: isSelected
                              ? Icon(Icons.check, color: Colors.white, size: 24)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 16),
                  
                  // Preview Section
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preview',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: accentColors.firstWhere(
                                  (accent) => accent['value'] == _selectedAccentColor
                                )['color'],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.fitness_center, color: Colors.white),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sample Card',
                                    style: TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    'This is how your cards will look',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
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
                // Save appearance settings
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Appearance settings saved!'),
                    backgroundColor: Color(0xFFEC4899),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFEC4899),
                foregroundColor: Colors.white,
              ),
              child: Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showHelpSupport() {
    HapticFeedback.lightImpact();
    
    final List<Map<String, dynamic>> helpTopics = [
      {
        'title': 'Getting Started',
        'icon': Icons.rocket_launch,
        'color': Color(0xFF3B82F6),
        'content': [
          'Set up your profile with current and target weight',
          'Choose your meal frequency (weekly/daily)',
          'Add your first meals to the meal bank',
          'Create your shopping list',
          'Start tracking your progress'
        ]
      },
      {
        'title': 'Meal Planning',
        'icon': Icons.restaurant,
        'color': Color(0xFF10B981),
        'content': [
          'Browse and add meals to your meal bank',
          'Plan your weekly meals in the Plan tab',
          'Mark meals as completed to track progress',
          'Add meal ingredients to shopping list automatically'
        ]
      },
      {
        'title': 'Shopping List',
        'icon': Icons.shopping_cart,
        'color': Color(0xFF8B5CF6),
        'content': [
          'Add items by category for better organization',
          'Check off items as you purchase them',
          'Track your shopping progress',
          'Filter items by category or search by name'
        ]
      },
      {
        'title': 'Progress Tracking',
        'icon': Icons.trending_up,
        'color': Color(0xFFF97316),
        'content': [
          'Monitor your daily calorie and protein intake',
          'Track weight progress towards your goal',
          'View weekly progress summaries',
          'Adjust goals as needed'
        ]
      },
      {
        'title': 'Tips & Tricks',
        'icon': Icons.lightbulb,
        'color': Color(0xFFEC4899),
        'content': [
          'Use meal tags to filter and organize',
          'Set realistic weight goals and timeframes',
          'Plan meals ahead to stay on track',
          'Use the shopping list to avoid impulse buys'
        ]
      }
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.help_outline, color: Color(0xFFF97316)),
            SizedBox(width: 8),
            Text('Help & Support'),
          ],
        ),
        content: Container(
          width: double.maxFinite,
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            children: [
              // Search bar
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search help topics...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              SizedBox(height: 16),
              
              // Help topics
              Expanded(
                child: ListView.builder(
                  itemCount: helpTopics.length,
                  itemBuilder: (context, index) {
                    final topic = helpTopics[index];
                    return ExpansionTile(
                      leading: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: topic['color'].withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(topic['icon'], color: topic['color']),
                      ),
                      title: Text(
                        topic['title'],
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      children: [
                        Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: (topic['content'] as List<String>).map((item) => Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.check_circle, 
                                    color: topic['color'], 
                                    size: 16
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(item),
                                  ),
                                ],
                              ),
                            )).toList(),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              
              // Contact support
              Container(
                margin: EdgeInsets.only(top: 16),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFFF97316).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFFF97316).withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Need more help?',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF97316),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Contact our support team for personalized assistance',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFF97316),
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            // Open email
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Opening email app...'),
                                backgroundColor: Color(0xFFF97316),
                              ),
                            );
                          },
                          icon: Icon(Icons.email, size: 16),
                          label: Text('Email'),
                          style: TextButton.styleFrom(
                            foregroundColor: Color(0xFFF97316),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            // Open chat
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Opening chat support...'),
                                backgroundColor: Color(0xFFF97316),
                              ),
                            );
                          },
                          icon: Icon(Icons.chat, size: 16),
                          label: Text('Chat'),
                          style: TextButton.styleFrom(
                            foregroundColor: Color(0xFFF97316),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('About Bulk in a Bowl'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0'),
            SizedBox(height: 8),
            Text('A muscle meal rotation planner for gym-goers and fitness enthusiasts.'),
            SizedBox(height: 16),
            Text('Built with Flutter and Material Design 3.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    HapticFeedback.lightImpact();
    
    String _selectedFormat = 'JSON';
    bool _includeMeals = true;
    bool _includeShoppingList = true;
    bool _includeProgress = true;
    bool _includeProfile = true;
    
    final List<String> formatOptions = ['JSON', 'CSV', 'PDF'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.download, color: Color(0xFF10B981)),
              SizedBox(width: 8),
              Text('Export Data'),
            ],
          ),
          // FIX: scrollable + constrained to prevent overflow
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.7,
              maxWidth: MediaQuery.of(context).size.width * 0.9,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Format Selection
                  Text('Export Format:', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    child: DropdownButtonFormField<String>(
                      value: _selectedFormat,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.file_copy),
                      ),
                      items: formatOptions.map((format) {
                        return DropdownMenuItem(
                          value: format,
                          child: Text(format),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            _selectedFormat = value;
                          });
                        }
                      },
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  // Data Selection
                  Text('Include Data:', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  
                  CheckboxListTile(
                    title: Text('User Profile'),
                    subtitle: Text('Personal information and goals'),
                    value: _includeProfile,
                    onChanged: (value) {
                      setDialogState(() {
                        _includeProfile = value ?? true;
                      });
                    },
                    activeColor: Color(0xFF10B981),
                  ),
                  
                  CheckboxListTile(
                    title: Text('Meal Bank'),
                    subtitle: Text('All saved meals and recipes'),
                    value: _includeMeals,
                    onChanged: (value) {
                      setDialogState(() {
                        _includeMeals = value ?? true;
                      });
                    },
                    activeColor: Color(0xFF10B981),
                  ),
                  
                  CheckboxListTile(
                    title: Text('Shopping Lists'),
                    subtitle: Text('Current and past shopping lists'),
                    value: _includeShoppingList,
                    onChanged: (value) {
                      setDialogState(() {
                        _includeShoppingList = value ?? true;
                      });
                    },
                    activeColor: Color(0xFF10B981),
                  ),
                  
                  CheckboxListTile(
                    title: Text('Progress Data'),
                    subtitle: Text('Weight and nutrition tracking'),
                    value: _includeProgress,
                    onChanged: (value) {
                      setDialogState(() {
                        _includeProgress = value ?? true;
                      });
                    },
                    activeColor: Color(0xFF10B981),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Info Section
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Color(0xFF10B981).withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, color: Color(0xFF10B981), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Export Information',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          '• JSON: Raw data format for backup/restore\n'
                          '• CSV: Spreadsheet format for analysis\n'
                          '• PDF: Human-readable report format',
                          style: TextStyle(
                            color: Color(0xFF10B981),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                // Simulate export process
                Navigator.pop(context);
                
                // Show progress dialog
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => AlertDialog(
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                        ),
                        SizedBox(height: 16),
                        Text('Exporting data...'),
                      ],
                    ),
                  ),
                );
                
                // Simulate export completion
                Future.delayed(Duration(seconds: 2), () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Data exported successfully!'),
                      backgroundColor: Color(0xFF10B981),
                      action: SnackBarAction(
                        label: 'Share',
                        textColor: Colors.white,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Opening share dialog...'),
                              backgroundColor: Color(0xFF10B981),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                });
              },
              icon: Icon(Icons.download),
              label: Text('Export'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF10B981),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Icon(Icons.person, size: 50, color: Colors.white);
  }

  void _showProfilePictureDialog() {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Profile Picture'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                final ImagePicker picker = ImagePicker();
                final XFile? image = await picker.pickImage(source: ImageSource.camera);
                if (image != null) {
                  setState(() {
                    userProfile = userProfile.copyWith(
                      profileImagePath: image.path,
                      selectedAvatar: null, // Clear avatar when using photo
                    );
                  });
                  await PreferenceService.saveUserProfile(userProfile);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Profile picture updated!')),
                  );
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final ImagePicker picker = ImagePicker();
                final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                if (image != null) {
                  setState(() {
                    userProfile = userProfile.copyWith(
                      profileImagePath: image.path,
                      selectedAvatar: null, // Clear avatar when using photo
                    );
                  });
                  await PreferenceService.saveUserProfile(userProfile);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Profile picture updated!')),
                  );
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.emoji_emotions),
              title: Text('Choose Avatar'),
              onTap: () {
                Navigator.pop(context);
                _showAvatarSelectionDialog();
              },
            ),
            if (userProfile.profileImagePath != null || userProfile.selectedAvatar != null)
              ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('Remove Picture', style: TextStyle(color: Colors.red)),
                onTap: () async {
                  Navigator.pop(context);
                  setState(() {
                    userProfile = userProfile.copyWith(
                      profileImagePath: null,
                      selectedAvatar: null,
                    );
                  });
                  await PreferenceService.saveUserProfile(userProfile);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Profile picture removed!')),
                  );
                },
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showAvatarSelectionDialog() {
    final List<String> avatars = [
      '😀', '😎', '🤓', '💪', '🏃‍♂️', '🧘‍♀️', '🥗', '🍎', '💧', '🌱',
      '🔥', '⚡', '🎯', '🏆', '💎', '🌟', '🌙', '☀️', '🌈', '🎨'
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Choose an Avatar'),
        content: Container(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: avatars.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () async {
                  Navigator.pop(context);
                  setState(() {
                    userProfile = userProfile.copyWith(
                      selectedAvatar: avatars[index],
                      profileImagePath: null, // Clear photo when using avatar
                    );
                  });
                  await PreferenceService.saveUserProfile(userProfile);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Avatar updated!')),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: userProfile.selectedAvatar == avatars[index]
                        ? Color(0xFF3B82F6).withOpacity(0.2)
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: userProfile.selectedAvatar == avatars[index]
                        ? Border.all(color: Color(0xFF3B82F6), width: 2)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      avatars[index],
                      style: TextStyle(fontSize: 24),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

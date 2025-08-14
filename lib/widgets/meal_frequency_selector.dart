import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';

class MealFrequencySelector extends StatefulWidget {
  final String selectedFrequency;
  final Function(String) onFrequencyChanged;

  const MealFrequencySelector({
    super.key,
    required this.selectedFrequency,
    required this.onFrequencyChanged,
  });

  @override
  _MealFrequencySelectorState createState() => _MealFrequencySelectorState();
}

class _MealFrequencySelectorState extends State<MealFrequencySelector> {
  late String selectedFrequency;

  @override
  void initState() {
    super.initState();
    selectedFrequency = widget.selectedFrequency;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.mealFrequency,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        SizedBox(height: AppDimensions.paddingLarge),
        Row(
          children: [
            Expanded(
              child: _buildFrequencyCard(
                frequency: 'weekly',
                title: 'Weekly',
                subtitle: '7 meals',
                description: 'Perfect for beginners',
                icon: Icons.calendar_today,
              ),
            ),
            SizedBox(width: AppDimensions.paddingMedium),
            Expanded(
              child: _buildFrequencyCard(
                frequency: 'split',
                title: 'Split',
                subtitle: '14 meals',
                description: 'For intermediate users',
                icon: Icons.view_week,
              ),
            ),
            SizedBox(width: AppDimensions.paddingMedium),
            Expanded(
              child: _buildFrequencyCard(
                frequency: 'daily',
                title: 'Daily',
                subtitle: '21 meals',
                description: 'Advanced meal prep',
                icon: Icons.view_day,
              ),
            ),
          ],
        ),
        SizedBox(height: AppDimensions.paddingMedium), // Add bottom spacing
      ],
    );
  }

  Widget _buildFrequencyCard({
    required String frequency,
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
  }) {
    bool isSelected = selectedFrequency == frequency;
    
    return GestureDetector(
      onTap: () => _updateFrequency(frequency),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        height: 180, // Significantly increased height to prevent text cutoff
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.textLight.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.2),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ] : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.surface : AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                size: 20,
              ),
            ),
            SizedBox(height: 12),
            
            // Title
            Text(
              title,
              style: TextStyle(
                color: isSelected ? AppColors.surface : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 4),
            
            // Subtitle
            Text(
              subtitle,
              style: TextStyle(
                color: isSelected ? AppColors.surface.withOpacity(0.8) : AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 8),
            
            // Description - using Flexible instead of Expanded for better control
            Flexible(
              child: Text(
                description,
                style: TextStyle(
                  color: isSelected ? AppColors.surface.withOpacity(0.7) : AppColors.textLight,
                  fontSize: 10,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
                maxLines: 4, // Increased max lines
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Add some bottom padding to ensure text doesn't touch the bottom
            SizedBox(height: 4),
          ],
        ),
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

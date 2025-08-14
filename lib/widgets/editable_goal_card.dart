import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';

class EditableGoalCard extends StatefulWidget {
  final String label;
  final double currentValue;
  final Function(double) onValueChanged;
  final String unit;
  final double minValue;
  final double maxValue;
  final double step;
  final IconData icon;
  final Color color;

  const EditableGoalCard({
    super.key,
    required this.label,
    required this.currentValue,
    required this.onValueChanged,
    required this.unit,
    required this.minValue,
    required this.maxValue,
    this.step = 1.0,
    required this.icon,
    required this.color,
  });

  @override
  _EditableGoalCardState createState() => _EditableGoalCardState();
}

class _EditableGoalCardState extends State<EditableGoalCard> {
  late double currentValue;
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    currentValue = widget.currentValue;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(AppDimensions.paddingSmall),
                      decoration: BoxDecoration(
                        color: widget.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                      ),
                      child: Icon(
                        widget.icon,
                        color: widget.color,
                        size: AppDimensions.iconMedium,
                      ),
                    ),
                    SizedBox(width: AppDimensions.paddingMedium),
                    Text(
                      widget.label,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      isEditing = !isEditing;
                    });
                  },
                  icon: Icon(
                    isEditing ? Icons.check : Icons.edit,
                    color: widget.color,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppDimensions.paddingMedium),
            if (isEditing) ...[
              _buildEditingControls(),
            ] else ...[
              _buildDisplayValue(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDisplayValue() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${currentValue.toInt()}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: widget.color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.unit,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingMedium,
            vertical: AppDimensions.paddingSmall,
          ),
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          ),
          child: Text(
            'Current Goal',
            style: TextStyle(
              color: widget.color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditingControls() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Adjust Goal',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${currentValue.toInt()} ${widget.unit}',
              style: TextStyle(
                color: widget.color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: AppDimensions.paddingMedium),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: currentValue,
                min: widget.minValue,
                max: widget.maxValue,
                divisions: ((widget.maxValue - widget.minValue) / widget.step).round(),
                activeColor: widget.color,
                inactiveColor: widget.color.withOpacity(0.2),
                onChanged: (value) {
                  setState(() {
                    currentValue = value;
                  });
                },
                onChangeEnd: (value) {
                  widget.onValueChanged(value);
                },
              ),
            ),
            SizedBox(width: AppDimensions.paddingMedium),
            Column(
              children: [
                IconButton(
                  onPressed: () => _adjustValue(widget.step),
                  icon: Icon(Icons.add, color: widget.color),
                  style: IconButton.styleFrom(
                    backgroundColor: widget.color.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                    ),
                  ),
                ),
                SizedBox(height: 4),
                IconButton(
                  onPressed: () => _adjustValue(-widget.step),
                  icon: Icon(Icons.remove, color: widget.color),
                  style: IconButton.styleFrom(
                    backgroundColor: widget.color.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: AppDimensions.paddingMedium),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${widget.minValue.toInt()}',
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 12,
              ),
            ),
            Text(
              '${widget.maxValue.toInt()}',
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _adjustValue(double adjustment) {
    HapticFeedback.lightImpact();
    double newValue = (currentValue + adjustment).clamp(widget.minValue, widget.maxValue);
    setState(() {
      currentValue = newValue;
    });
    widget.onValueChanged(newValue);
  }
}

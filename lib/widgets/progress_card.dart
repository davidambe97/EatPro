import 'dart:math' as math;
import 'package:flutter/material.dart';

class ProgressCard extends StatelessWidget {
  final String title;
  final int current;
  final int target;
  final Color gradientStart;
  final Color gradientEnd;
  final IconData icon;
  final String unit;

  const ProgressCard({
    super.key,
    required this.title,
    required this.current,
    required this.target,
    required this.gradientStart,
    required this.gradientEnd,
    required this.icon,
    this.unit = '',
  });

  @override
  Widget build(BuildContext context) {
    final double progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    final int left = math.max(0, target - current);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Compact mode for small cards to avoid RenderFlex overflow
        final bool compact = constraints.maxHeight < 140 || constraints.maxWidth < 170;

        final double pad = compact ? 12 : 16;
        final double titleSize = compact ? 12 : 14;
        final double valueSize = compact ? 20 : 24;
        final double subSize = compact ? 11 : 12;
        final double gapTop = compact ? 8 : 16;
        final double progHeight = compact ? 4 : 6;

        return Container(
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [gradientStart, gradientEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: gradientStart.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text block
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: titleSize,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$current$unit',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: valueSize,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'of $target$unit',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: subSize,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Icon
                  Container(
                    padding: EdgeInsets.all(compact ? 6 : 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: compact ? 20 : 24,
                    ),
                  ),
                ],
              ),

              // Spacer ensures bottom section stays inside available height
              const Spacer(),

              // Bottom progress section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: gapTop / 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: subSize,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '$left$unit left',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: subSize,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: progress.isNaN ? 0 : progress,
                    backgroundColor: Colors.white30,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: progHeight,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
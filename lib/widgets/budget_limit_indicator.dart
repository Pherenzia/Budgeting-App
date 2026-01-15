import 'package:flutter/material.dart';

/// Widget to indicate budget status with color coding
/// Green: < 80% spent
/// Yellow: 80-100% spent
/// Red: > 100% spent (over budget)
class BudgetLimitIndicator extends StatelessWidget {
  final double progressPercentage; // 0-100
  final double? threshold; // Warning threshold (default 80)
  
  const BudgetLimitIndicator({
    super.key,
    required this.progressPercentage,
    this.threshold = 80.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    Color indicatorColor;
    IconData indicatorIcon;
    String statusText;
    
    if (progressPercentage >= 100) {
      indicatorColor = Colors.red;
      indicatorIcon = Icons.warning;
      statusText = 'Over Budget';
    } else if (progressPercentage >= (threshold ?? 80.0)) {
      indicatorColor = Colors.orange;
      indicatorIcon = Icons.warning_amber;
      statusText = 'Approaching Limit';
    } else {
      indicatorColor = Colors.green;
      indicatorIcon = Icons.check_circle;
      statusText = 'On Track';
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: indicatorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: indicatorColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            indicatorIcon,
            size: 16,
            color: indicatorColor,
          ),
          const SizedBox(width: 6),
          Text(
            statusText,
            style: TextStyle(
              color: indicatorColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}







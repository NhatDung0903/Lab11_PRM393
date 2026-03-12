import 'package:flutter/material.dart';
import '../core/app_keys.dart';

/// Empty Task State Widget
/// 
/// Displayed when there are no tasks in the list.
/// 
/// This widget is used to demonstrate:
/// - Widget testing for empty state (LAB 11.2)
/// - Conditional rendering based on data
/// - Testable UI components
/// 
/// Tested in: test/widget/task_list_widget_test.dart
/// Test: "should display empty state when no tasks"
class EmptyTaskState extends StatelessWidget {
  const EmptyTaskState({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Center(
      // Key for widget testing - required for LAB 11.2
      key: AppKeys.emptyStateText,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          // Exact text required by LAB 11.2 specifications
          Text(
            'No tasks yet. Add one!',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

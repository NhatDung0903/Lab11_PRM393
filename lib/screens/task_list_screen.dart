import 'package:flutter/material.dart';
import '../widgets/task_input_bar.dart';
import '../widgets/task_list_view.dart';

/// Task List Screen
/// 
/// Main screen displaying all tasks with ability to add new ones.
/// 
/// This screen is used to demonstrate:
/// - Widget testing (LAB 11.2)
/// - Empty state testing
/// - User interaction testing (add task)
/// - Multiple task display
/// 
/// Tested in:
/// - test/widget/task_list_widget_test.dart
/// - test/widget/task_navigation_test.dart
/// - test/widget/task_integration_test.dart
/// 
/// DevTools Demo:
/// - Widget Inspector: Explore widget tree structure
/// - Performance: Monitor rebuilds when tasks change
/// - Layout: Inspect constraints and render boxes
class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar title required by LAB specifications
      appBar: AppBar(
        title: const Text('Task List'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Input bar at the top
          // Tested in: task_list_widget_test.dart
          // Test: enter text -> tap add -> verify UI updates
          const TaskInputBar(),
          
          const Divider(height: 1),
          
          // List of tasks or empty state
          // Tested in: task_list_widget_test.dart
          // Tests:
          // - Empty state: "No tasks yet. Add one!"
          // - Add task: verify task appears
          // - Multiple tasks: add two, verify both visible
          const Expanded(
            child: TaskListView(),
          ),
        ],
      ),
    );
  }
}

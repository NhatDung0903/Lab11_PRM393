import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_keys.dart';
import '../providers/task_provider.dart';
import 'task_tile.dart';
import 'empty_task_state.dart';
import '../screens/task_detail_screen.dart';

/// Task List View Widget
/// 
/// Displays list of tasks or empty state.
/// 
/// This widget is used to demonstrate:
/// - Conditional rendering (empty vs. list)
/// - ListView for scrollable content
/// - Navigation to detail screen
/// 
/// Tested in:
/// - test/widget/task_list_widget_test.dart (empty state, add tasks)
/// - test/widget/task_navigation_test.dart (tap to navigate)
/// 
/// DevTools Demo:
/// - Inspect ListView structure
/// - Check rebuild behavior when tasks change
/// - Discuss potential overflow with very long titles
class TaskListView extends StatelessWidget {
  const TaskListView({super.key});
  
  @override
  Widget build(BuildContext context) {
    // Consumer rebuilds only this widget when tasks change
    // Demo in DevTools: show rebuilds when adding/deleting tasks
    return Consumer<TaskProvider>(
      builder: (context, provider, child) {
        final tasks = provider.tasks;
        
        // Show empty state if no tasks
        // Tested in: task_list_widget_test.dart
        if (tasks.isEmpty) {
          return const EmptyTaskState();
        }
        
        // Show list of tasks
        // Key for widget testing
        return ListView.builder(
          key: AppKeys.taskListView,
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            
            return TaskTile(
              task: task,
              // Navigate to detail screen on tap
              // Tested in: task_navigation_test.dart
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TaskDetailScreen(taskId: task.id),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_keys.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

/// Task Tile Widget
/// 
/// Displays a single task with checkbox, title, and delete button.
/// 
/// This widget is used to demonstrate:
/// - Reusable component design
/// - User interaction testing (tap, checkbox)
/// - State management (toggle, delete)
/// 
/// Tested in:
/// - test/widget/task_list_widget_test.dart
/// - test/widget/task_navigation_test.dart
/// - test/widget/task_integration_test.dart
class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  
  const TaskTile({
    super.key,
    required this.task,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        // Key for widget testing - dynamic based on task ID
        key: AppKeys.taskTile(task.id),
        
        // Checkbox for completed status
        leading: Checkbox(
          // Key for testing checkbox toggle
          key: AppKeys.taskCheckbox(task.id),
          value: task.completed,
          onChanged: (_) {
            // Toggle task completion via provider
            context.read<TaskProvider>().toggleTask(task.id);
          },
        ),
        
        // Task title with strikethrough if completed
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.completed 
              ? TextDecoration.lineThrough 
              : TextDecoration.none,
            color: task.completed 
              ? Colors.grey 
              : Colors.black,
          ),
        ),
        
        // Optional description
        subtitle: task.description != null
          ? Text(
              task.description!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          : null,
        
        // Tap to open detail screen
        // Tested in task_navigation_test.dart
        onTap: onTap,
        
        // Delete button
        trailing: IconButton(
          // Key for testing delete action
          key: AppKeys.taskDeleteButton(task.id),
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () {
            // Delete task via provider
            context.read<TaskProvider>().deleteTask(task.id);
          },
        ),
      ),
    );
  }
}

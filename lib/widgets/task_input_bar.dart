import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_keys.dart';
import '../providers/task_provider.dart';

/// Task Input Bar Widget
/// 
/// Provides text field and button to add new tasks.
/// 
/// This widget is used to demonstrate:
/// - Widget testing for user input (LAB 11.2)
/// - Testing text entry and button taps
/// - State updates after user actions
/// 
/// Tested in: test/widget/task_list_widget_test.dart
/// Tests: "should add task when user enters text and taps add"
class TaskInputBar extends StatefulWidget {
  const TaskInputBar({super.key});
  
  @override
  State<TaskInputBar> createState() => _TaskInputBarState();
}

class _TaskInputBarState extends State<TaskInputBar> {
  final TextEditingController _controller = TextEditingController();
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  void _addTask() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;
    
    // Add task via provider
    context.read<TaskProvider>().addTask(title);
    
    // Clear input field
    _controller.clear();
  }
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          // Text field for task title
          Expanded(
            child: TextField(
              // Key for widget testing - required for LAB 11.2
              key: AppKeys.taskTextField,
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Enter task title',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              // Allow pressing Enter to add task
              onSubmitted: (_) => _addTask(),
            ),
          ),
          const SizedBox(width: 8),
          // Add button
          ElevatedButton(
            // Key for widget testing - required for LAB 11.2
            key: AppKeys.addTaskButton,
            onPressed: _addTask,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_keys.dart';
import '../providers/task_provider.dart';

/// Task Detail Screen
/// 
/// Allows viewing and editing a single task.
/// 
/// This screen is used to demonstrate:
/// - Navigation testing (LAB 11.3)
/// - Integration testing (LAB 11.4)
/// - Edit and save flow
/// 
/// Tested in:
/// - test/widget/task_navigation_test.dart
///   Test: Navigate from list -> verify "Task Detail" title
///   Test: Verify detailTitleField exists
/// - test/widget/task_integration_test.dart
///   Test: Full flow - add -> navigate -> edit -> save -> verify
/// 
/// DevTools Demo:
/// - TextField controller state
/// - Form validation (if added)
/// - Navigation stack inspection
class TaskDetailScreen extends StatefulWidget {
  final String taskId;
  
  const TaskDetailScreen({
    super.key,
    required this.taskId,
  });
  
  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  
  @override
  void initState() {
    super.initState();
    
    // Initialize controllers with task data
    final provider = context.read<TaskProvider>();
    final task = provider.getTask(widget.taskId);
    
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
  }
  
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  
  void _saveTask() {
    final provider = context.read<TaskProvider>();
    final task = provider.getTask(widget.taskId);
    
    if (task == null) {
      Navigator.pop(context);
      return;
    }
    
    // Update task with new values
    final updatedTask = task.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
    );
    
    provider.updateTask(updatedTask);
    
    // Return to list screen
    Navigator.pop(context);
  }
  
  @override
  Widget build(BuildContext context) {
    final provider = context.read<TaskProvider>();
    final task = provider.getTask(widget.taskId);
    
    // Handle case where task was deleted
    if (task == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pop(context);
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    return Scaffold(
      // AppBar title required by LAB 11.3 specifications
      // Tested in: task_navigation_test.dart
      appBar: AppBar(
        title: const Text('Task Detail'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title field
            // Key required by LAB 11.3 specifications
            // Tested in: task_navigation_test.dart, task_integration_test.dart
            TextField(
              key: AppKeys.detailTitleField,
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Description field
            TextField(
              key: AppKeys.detailDescriptionField,
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            
            const SizedBox(height: 24),
            
            // Save button
            // Key required by LAB 11.4 specifications
            // Tested in: task_integration_test.dart
            ElevatedButton(
              key: AppKeys.detailSaveButton,
              onPressed: _saveTask,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Save',
                style: TextStyle(fontSize: 16),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Task info (for demo purposes)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status: ${task.completed ? "Completed" : "Pending"}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'ID: ${task.id}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

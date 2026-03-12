import '../models/task.dart';

/// Task Repository
/// 
/// Data layer for managing tasks with in-memory storage.
/// 
/// This repository is used to demonstrate:
/// - Unit testing of data layer (LAB 11.1)
/// - Testing CRUD operations without external dependencies
/// - Repository pattern for clean architecture
/// 
/// Tested in: test/unit/task_repository_test.dart
class TaskRepository {
  /// In-memory storage for tasks
  /// Using a list allows simple CRUD operations for demo purposes
  final List<Task> _tasks = [];
  
  /// Get all tasks
  /// 
  /// Returns a copy to prevent external modifications
  List<Task> getAllTasks() {
    return List.unmodifiable(_tasks);
  }
  
  /// Add a new task
  /// 
  /// Tested in task_repository_test.dart:
  /// - Verify task count increases
  /// - Verify task is stored with correct title
  void addTask(String title) {
    final task = Task(title: title);
    _tasks.add(task);
  }
  
  /// Delete a task by ID
  /// 
  /// Tested in task_repository_test.dart:
  /// - Verify task is removed
  /// - Verify task count decreases
  void deleteTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
  }
  
  /// Update an existing task
  /// 
  /// Tested in task_repository_test.dart:
  /// - Verify task fields are updated
  /// - Verify task ID remains the same
  void updateTask(Task updatedTask) {
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
    }
  }
  
  /// Get a single task by ID
  /// 
  /// Useful for detail screen and testing
  Task? getTaskById(String id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }
  
  /// Seed tasks for testing or demo purposes
  /// 
  /// Used in:
  /// - test/widget/task_navigation_test.dart (seed before navigation test)
  /// - test/helpers/seeded_test_app.dart
  void seedTasks(List<Task> tasks) {
    _tasks.clear();
    _tasks.addAll(tasks);
  }
  
  /// Clear all tasks
  /// 
  /// Useful for test cleanup
  void clear() {
    _tasks.clear();
  }
  
  /// Get task count
  /// 
  /// Useful for testing and empty state logic
  int get taskCount => _tasks.length;
}

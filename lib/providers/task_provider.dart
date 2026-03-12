import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../repository/task_repository.dart';

/// Task Provider
/// 
/// State management layer using ChangeNotifier pattern.
/// Connects UI to data repository.
/// 
/// Architecture flow: UI -> TaskProvider -> TaskRepository -> Task Model
/// 
/// This provider demonstrates:
/// - State management with Provider package
/// - Separation of concerns (UI doesn't directly access repository)
/// - notifyListeners() for reactive updates
/// - DevTools debugging: inspect widget rebuilds
/// 
/// Used in:
/// - All widget tests (via test helpers)
/// - screens/task_list_screen.dart
/// - screens/task_detail_screen.dart
class TaskProvider extends ChangeNotifier {
  final TaskRepository _repository;
  
  /// Creates a TaskProvider with a repository
  /// 
  /// In production: pass singleton repository
  /// In tests: pass fresh repository instance for isolation
  TaskProvider(this._repository);
  
  /// Get all tasks from repository
  /// 
  /// UI listens to this via Consumer<TaskProvider> or Provider.of
  List<Task> get tasks => _repository.getAllTasks();
  
  /// Get task count (useful for empty state)
  int get taskCount => _repository.taskCount;
  
  /// Get a single task by ID
  Task? getTask(String id) => _repository.getTaskById(id);
  
  /// Add a new task
  /// 
  /// Flow:
  /// 1. Repository creates and stores task
  /// 2. notifyListeners() triggers UI rebuild
  /// 3. Task appears in list immediately
  /// 
  /// Tested in: test/widget/task_list_widget_test.dart
  void addTask(String title) {
    if (title.trim().isEmpty) return;
    _repository.addTask(title);
    notifyListeners(); // Triggers rebuild - demo in DevTools!
  }
  
  /// Delete a task
  /// 
  /// Flow:
  /// 1. Repository removes task
  /// 2. notifyListeners() triggers UI rebuild
  /// 3. Task disappears from list
  /// 
  /// Tested in: test/unit/task_repository_test.dart
  void deleteTask(String id) {
    _repository.deleteTask(id);
    notifyListeners();
  }
  
  /// Toggle task completion status
  /// 
  /// Flow:
  /// 1. Get current task
  /// 2. Toggle completed status
  /// 3. Update in repository
  /// 4. Notify listeners
  /// 
  /// Tested in:
  /// - test/unit/task_model_test.dart (toggle logic)
  /// - widget tests (UI updates)
  void toggleTask(String id) {
    final task = _repository.getTaskById(id);
    if (task != null) {
      final toggled = task.toggle();
      _repository.updateTask(toggled);
      notifyListeners();
    }
  }
  
  /// Update a task with new values
  /// 
  /// Flow:
  /// 1. Repository updates task
  /// 2. notifyListeners() triggers rebuild
  /// 3. Changes visible in UI
  /// 
  /// Tested in: test/widget/task_integration_test.dart
  void updateTask(Task updatedTask) {
    _repository.updateTask(updatedTask);
    notifyListeners();
  }
  
  /// Seed tasks (for testing and demo)
  /// 
  /// Used in:
  /// - test/widget/task_navigation_test.dart
  /// - test/helpers/seeded_test_app.dart
  void seedTasks(List<Task> tasks) {
    _repository.seedTasks(tasks);
    notifyListeners();
  }
  
  /// Clear all tasks (for testing cleanup)
  void clear() {
    _repository.clear();
    notifyListeners();
  }
}

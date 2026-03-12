import 'package:uuid/uuid.dart';

/// Task Model
/// 
/// Represents a single task in the Taskly App.
/// 
/// This model is used to demonstrate:
/// - Unit testing of business logic (LAB 11.1)
/// - Testing default values
/// - Testing methods (toggle)
/// - copyWith pattern for immutability
class Task {
  /// Unique identifier for the task
  final String id;
  
  /// Title of the task (required)
  final String title;
  
  /// Optional description providing more details
  final String? description;
  
  /// Optional due date for the task
  final DateTime? dueDate;
  
  /// Whether the task is completed (default: false)
  /// This default value is tested in task_model_test.dart
  final bool completed;
  
  /// Creates a new Task
  /// 
  /// If no [id] is provided, a unique UUID is generated.
  /// [completed] defaults to false if not specified.
  Task({
    String? id,
    required this.title,
    this.description,
    this.dueDate,
    this.completed = false, // Default value - tested in LAB 11.1
  }) : id = id ?? const Uuid().v4();
  
  /// Toggles the completed status
  /// 
  /// This method is tested in task_model_test.dart:
  /// - toggle once: false -> true
  /// - toggle twice: false -> true -> false
  Task toggle() {
    return copyWith(completed: !completed);
  }
  
  /// Creates a copy of this task with optional field updates
  /// 
  /// Used for immutable state updates throughout the app.
  /// Tested in task_repository_test.dart for updateTask scenarios.
  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? completed,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      completed: completed ?? this.completed,
    );
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task && other.id == id;
  }
  
  @override
  int get hashCode => id.hashCode;
  
  @override
  String toString() {
    return 'Task(id: $id, title: $title, completed: $completed)';
  }
}

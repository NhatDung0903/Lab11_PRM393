import 'package:flutter/widgets.dart';

/// Centralized Keys for Widget Testing
/// 
/// This file contains all the keys used throughout the Taskly App
/// to enable stable and reliable widget testing.
/// 
/// Keys are essential for:
/// - Locating specific widgets in widget tests
/// - Ensuring tests are stable across UI refactoring
/// - Navigation testing
/// - Integration testing
class AppKeys {
  // Task List Screen Keys
  static const Key taskTextField = Key('taskTextField');
  static const Key addTaskButton = Key('addTaskButton');
  static const Key taskListView = Key('taskListView');
  static const Key emptyStateText = Key('emptyStateText');
  
  // Task Detail Screen Keys
  static const Key detailTitleField = Key('detailTitleField');
  static const Key detailSaveButton = Key('detailSaveButton');
  static const Key detailDescriptionField = Key('detailDescriptionField');
  
  // Task Tile Keys (dynamic)
  /// Returns a unique key for a task tile based on task ID
  static Key taskTile(String taskId) => Key('taskTile_$taskId');
  
  /// Returns a unique key for a task checkbox based on task ID
  static Key taskCheckbox(String taskId) => Key('taskCheckbox_$taskId');
  
  /// Returns a unique key for a task delete button based on task ID
  static Key taskDeleteButton(String taskId) => Key('taskDeleteButton_$taskId');
}

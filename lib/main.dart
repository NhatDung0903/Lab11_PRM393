import 'package:flutter/material.dart';
import 'app/taskly_app.dart';

/// Taskly App - Module 11: Testing & Debugging in Flutter
/// 
/// Main entry point for the application.
/// 
/// This project demonstrates:
/// - Unit Testing (LAB 11.1)
/// - Widget Testing (LAB 11.2)
/// - Navigation Testing (LAB 11.3)
/// - Integration Testing (LAB 11.4)
/// - DevTools Debugging (LAB 11.4)
/// - Testing Best Practices (LAB 11.5)
/// 
/// Architecture:
/// UI Layer -> State Layer (Provider) -> Data Layer (Repository) -> Model Layer
/// 
/// To run the app:
///   flutter run
/// 
/// To run tests:
///   flutter test
/// 
/// To run specific test file:
///   flutter test test/unit/task_model_test.dart
void main() {
  runApp(const TasklyApp());
}

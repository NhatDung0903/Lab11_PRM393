import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../repository/task_repository.dart';
import '../screens/task_list_screen.dart';

/// Taskly App
/// 
/// Main application widget with provider setup.
/// 
/// Architecture:
/// - ChangeNotifierProvider wraps the app
/// - TaskProvider manages state
/// - TaskRepository handles data
/// - TaskListScreen is the home screen
/// 
/// This setup demonstrates:
/// - Clean architecture separation
/// - Dependency injection (repository -> provider)
/// - State management with Provider package
class TasklyApp extends StatelessWidget {
  const TasklyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Create provider with repository
      // In tests, we provide a fresh instance for isolation
      create: (_) => TaskProvider(TaskRepository()),
      child: MaterialApp(
        title: 'Taskly App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        // Home screen
        home: const TaskListScreen(),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lab11/models/task.dart';
import 'package:lab11/providers/task_provider.dart';
import 'package:lab11/repository/task_repository.dart';

/// Seeded Test App Wrapper
/// 
/// Cung cấp wrapper MaterialApp với các task đã được seed trước cho testing.
/// 
/// Helper này được sử dụng trong:
/// - test/widget/task_navigation_test.dart
///   (cần task có sẵn để test điều hướng)
/// 
/// Lợi ích:
/// - Dễ dàng test điều hướng (yêu cầu dữ liệu có sẵn)
/// - Dữ liệu seed nhất quán qua các tests
/// - Cô lập với dữ liệu thực tế
class SeededTestApp extends StatelessWidget {
  final Widget child;
  final List<Task> seedTasks;
  
  const SeededTestApp({
    super.key,
    required this.child,
    required this.seedTasks,
  });
  
  @override
  Widget build(BuildContext context) {
    final repository = TaskRepository();
    repository.seedTasks(seedTasks);
    
    return ChangeNotifierProvider(
      create: (_) => TaskProvider(repository),
      child: MaterialApp(
        home: child,
      ),
    );
  }
}

/// Pump Seeded Test App
/// 
/// Hàm helper để pump widget với các task đã được seed trước.
/// 
/// Cách sử dụng trong tests:
/// ```dart
/// final seedTask = Task(id: 'test-1', title: 'Test Task');
/// await pumpSeededTestApp(tester, TaskListScreen(), [seedTask]);
/// ```
Future<void> pumpSeededTestApp(
  WidgetTester tester,
  Widget child,
  List<Task> seedTasks,
) async {
  await tester.pumpWidget(
    SeededTestApp(
      seedTasks: seedTasks,
      child: child,
    ),
  );
}

/// Create Sample Tasks
/// 
/// Helper để tạo các sample tasks nhất quán cho testing.
/// 
/// Cách sử dụng:
/// ```dart
/// final tasks = createSampleTasks(count: 3);
/// ```
List<Task> createSampleTasks({int count = 1}) {
  return List.generate(
    count,
    (index) => Task(
      id: 'test-task-${index + 1}',
      title: 'Sample Task ${index + 1}',
      description: 'Description for task ${index + 1}',
    ),
  );
}

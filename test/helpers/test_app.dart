import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lab11/providers/task_provider.dart';
import 'package:lab11/repository/task_repository.dart';

/// Test App Wrapper
/// 
/// Cung cấp wrapper MaterialApp cho widget tests với provider setup mới.
/// 
/// Helper này được sử dụng trong:
/// - test/widget/task_list_widget_test.dart
/// - test/widget/task_integration_test.dart
/// 
/// Lợi ích:
/// - Setup test nhất quán
/// - Trạng thái cô lập (repository mới cho mỗi test)
/// - Nguyên tắc DRY (không lặp lại MaterialApp + Provider setup)
class TestApp extends StatelessWidget {
  final Widget child;
  final TaskRepository? repository;
  
  const TestApp({
    super.key,
    required this.child,
    this.repository,
  });
  
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Sử dụng repository được cung cấp hoặc tạo mới
      create: (_) => TaskProvider(repository ?? TaskRepository()),
      child: MaterialApp(
        home: child,
      ),
    );
  }
}

/// Pump Test App
/// 
/// Hàm helper để pump widget được bao bọc trong TestApp.
/// 
/// Cách sử dụng trong tests:
/// ```dart
/// await pumpTestApp(tester, TaskListScreen());
/// ```
Future<void> pumpTestApp(
  WidgetTester tester,
  Widget child, {
  TaskRepository? repository,
}) async {
  await tester.pumpWidget(
    TestApp(
      repository: repository,
      child: child,
    ),
  );
}

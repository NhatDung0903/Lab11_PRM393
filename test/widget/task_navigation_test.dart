import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab11/core/app_keys.dart';
import 'package:lab11/models/task.dart';
import 'package:lab11/screens/task_list_screen.dart';
import '../helpers/seeded_test_app.dart';

/// LAB 11.3 – Navigation Testing
/// 
/// Các bài test cho việc điều hướng giữa các màn hình.
/// 
/// Demo:
/// - Navigation testing với pumpAndSettle
/// - Seed dữ liệu test
/// - Tìm widget sau khi điều hướng
/// - Test luồng nhiều màn hình
/// - Mẫu AAA (Chuẩn bị-Hành động-Kiểm tra)
/// 
/// Các test này kiểm tra điều hướng hoạt động đúng trong toàn bộ ứng dụng.
void main() {
  group('Các Test cho Task Navigation', () {
    testWidgets('nên điều hướng đến Task Detail khi task được nhấn', 
        (tester) async {
      // Chuẩn bị
      // Seed repository với một task
      final seedTask = Task(
        id: 'test-task-1',
        title: 'Test Task for Navigation',
        description: 'This task is used for navigation testing',
      );
      
      await pumpSeededTestApp(
        tester,
        const TaskListScreen(),
        [seedTask],
      );
      
      // Kiểm tra task hiển thị trong danh sách
      expect(find.text('Test Task for Navigation'), findsOneWidget);
      
      // Hành động
      // Nhấn vào task tile
      await tester.tap(find.byKey(AppKeys.taskTile(seedTask.id)));
      
      // Đợi animation điều hướng hoàn thành
      await tester.pumpAndSettle();
      
      // Kiểm tra
      // Xác minh đang ở màn hình Task Detail
      expect(find.text('Task Detail'), findsOneWidget); // Tiêu đề AppBar
      expect(find.byKey(AppKeys.detailTitleField), findsOneWidget);
      expect(find.byKey(AppKeys.detailSaveButton), findsOneWidget);
      
      // Kiểm tra dữ liệu task được hiển thị
      final titleField = tester.widget<TextField>(
        find.byKey(AppKeys.detailTitleField),
      );
      expect(titleField.controller?.text, 'Test Task for Navigation');
    });
    
    testWidgets('nên điều hướng về Task List khi nhấn nút quay lại',
        (tester) async {
      // Chuẩn bị
      final seedTask = Task(
        id: 'test-task-2',
        title: 'Back Navigation Test',
      );
      
      await pumpSeededTestApp(
        tester,
        const TaskListScreen(),
        [seedTask],
      );
      
      // Điều hướng đến detail
      await tester.tap(find.byKey(AppKeys.taskTile(seedTask.id)));
      await tester.pumpAndSettle();
      
      // Kiểm tra đang ở màn hình detail
      expect(find.text('Task Detail'), findsOneWidget);
      
      // Hành động
      // Nhấn nút quay lại
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      
      // Kiểm tra
      // Xác minh đã quay lại màn hình danh sách
      expect(find.text('Task List'), findsOneWidget);
      expect(find.text('Back Navigation Test'), findsOneWidget);
    });
    
    testWidgets('nên hiển thị đúng task khi có nhiều tasks',
        (tester) async {
      // Chuẩn bị
      final tasks = createSampleTasks(count: 3);
      
      await pumpSeededTestApp(
        tester,
        const TaskListScreen(),
        tasks,
      );
      
      // Hành động
      // Nhấn vào task thứ hai
      await tester.tap(find.byKey(AppKeys.taskTile(tasks[1].id)));
      await tester.pumpAndSettle();
      
      // Kiểm tra
      // Xác minh task đúng được hiển thị
      final titleField = tester.widget<TextField>(
        find.byKey(AppKeys.detailTitleField),
      );
      expect(titleField.controller?.text, 'Sample Task 2');
    });
  });
}

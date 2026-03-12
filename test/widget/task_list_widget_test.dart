import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab11/core/app_keys.dart';
import 'package:lab11/screens/task_list_screen.dart';
import '../helpers/test_app.dart';

/// LAB 11.2 – Widget Testing: Task List
/// 
/// Các bài test cho các thành phần UI của Task List.
/// 
/// Demo:
/// - Widget testing với pumpWidget
/// - Test các tương tác người dùng (enterText, tap)
/// - Test cập nhật UI sau khi state thay đổi
/// - Tìm widget theo Key
/// - Mẫu AAA (Chuẩn bị-Hành động-Kiểm tra)
/// 
/// Các test này kiểm tra UI hoạt động đúng mà không cần chạy trên thiết bị.
void main() {
  group('Các Test cho Task List Widget', () {
    testWidgets('nên hiển thị trạng thái trống khi chưa có task', (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Hành động
      // (không cần hành động, chỉ kiểm tra trạng thái ban đầu)
      
      // Kiểm tra
      expect(find.text('No tasks yet. Add one!'), findsOneWidget);
      expect(find.byKey(AppKeys.emptyStateText), findsOneWidget);
    });
    
    testWidgets('nên thêm task khi người dùng nhập text và nhấn thêm', 
        (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Kiểm tra trạng thái trống ban đầu
      expect(find.text('No tasks yet. Add one!'), findsOneWidget);
      
      // Hành động
      // Nhập tiêu đề task
      await tester.enterText(
        find.byKey(AppKeys.taskTextField),
        'My First Task',
      );
      
      // Nhấn nÚt thêm
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      
      // Rebuild widget sau khi state thay đổi
      await tester.pump();
      
      // Kiểm tra
      expect(find.text('My First Task'), findsOneWidget);
      expect(find.text('No tasks yet. Add one!'), findsNothing);
      expect(find.byKey(AppKeys.taskListView), findsOneWidget);
    });
    
    testWidgets('nên hiển thị nhiều tasks', (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Hành động
      // Thêm task thứ nhất
      await tester.enterText(
        find.byKey(AppKeys.taskTextField),
        'Task One',
      );
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      await tester.pump();
      
      // Thêm task thứ hai
      await tester.enterText(
        find.byKey(AppKeys.taskTextField),
        'Task Two',
      );
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      await tester.pump();
      
      // Kiểm tra
      expect(find.text('Task One'), findsOneWidget);
      expect(find.text('Task Two'), findsOneWidget);
      expect(find.text('No tasks yet. Add one!'), findsNothing);
    });
    
    testWidgets('nên xóa nội dung ô nhập sau khi thêm task', (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Hành động
      await tester.enterText(
        find.byKey(AppKeys.taskTextField),
        'Test Task',
      );
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      await tester.pump();
      
      // Kiểm tra
      final textField = tester.widget<TextField>(
        find.byKey(AppKeys.taskTextField),
      );
      expect(textField.controller?.text, isEmpty);
    });
    
    testWidgets('không nên thêm task với tiêu đề trống', (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Hành động
      // Thử thêm mà không nhập text
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      await tester.pump();
      
      // Kiểm tra
      expect(find.text('No tasks yet. Add one!'), findsOneWidget);
    });
    
    testWidgets('nên xóa task khi nhấn nút xóa', 
        (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Thêm một task trước
      await tester.enterText(
        find.byKey(AppKeys.taskTextField),
        'Task to Delete',
      );
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      await tester.pump();
      
      expect(find.text('Task to Delete'), findsOneWidget);
      
      // Hành động
      // Nhấn nút xóa
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();
      
      // Kiểm tra
      expect(find.text('Task to Delete'), findsNothing);
      expect(find.text('No tasks yet. Add one!'), findsOneWidget);
    });
    
    testWidgets('nên chuyển trạng thái hoàn thành của task', (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Thêm một task
      await tester.enterText(
        find.byKey(AppKeys.taskTextField),
        'Task to Toggle',
      );
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      await tester.pump();
      
      // Hành động
      // Nhấn checkbox
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      
      // Kiểm tra
      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, true);
    });
  });
}

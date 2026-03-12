import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab11/core/app_keys.dart';
import 'package:lab11/screens/task_list_screen.dart';
import '../helpers/test_app.dart';

/// LAB 11.4 – Integration Testing
/// 
/// Các bài test cho luồng người dùng hoàn chỉnh qua nhiều màn hình.
/// 
/// Demo:
/// - End-to-end testing
/// - Tương tác nhiều màn hình
/// - Lưu trữ trạng thái qua điều hướng
/// - Hành trình người dùng hoàn chỉnh
/// - Mẫu AAA (Chuẩn bị-Hành động-Kiểm tra)
/// 
/// Các test này kiểm tra toàn bộ ứng dụng hoạt động cùng nhau đúng cách.
void main() {
  group('Các Test Tích hợp Task', () {
    testWidgets('nên hoàn thành chu kỳ sống task đầy đủ: thêm, sửa, lưu, kiểm tra',
        (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Kiểm tra trạng thái ban đầu
      expect(find.text('No tasks yet. Add one!'), findsOneWidget);
      
      // Hành động: Bước 1 - Thêm task mới
      await tester.enterText(
        find.byKey(AppKeys.taskTextField),
        'Original Title',
      );
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      await tester.pump();
      
      // Kiểm tra task đã được thêm
      expect(find.text('Original Title'), findsOneWidget);
      
      // Hành động: Bước 2 - Nhấn task để điều hướng đến màn hình chi tiết
      await tester.tap(find.text('Original Title'));
      await tester.pumpAndSettle();
      
      // Kiểm tra đang ở màn hình chi tiết
      expect(find.text('Task Detail'), findsOneWidget);
      expect(find.byKey(AppKeys.detailTitleField), findsOneWidget);
      
      // Hành động: Bước 3 - Sửa tiêu đề task
      await tester.enterText(
        find.byKey(AppKeys.detailTitleField),
        'Updated Title',
      );
      
      // Hành động: Bước 4 - Lưu các thay đổi
      await tester.tap(find.byKey(AppKeys.detailSaveButton));
      await tester.pumpAndSettle();
      
      // Kiểm tra: Xác minh đã quay lại màn hình danh sách với tiêu đề mới
      expect(find.text('Task List'), findsOneWidget);
      expect(find.text('Updated Title'), findsOneWidget);
      expect(find.text('Original Title'), findsNothing);
    });
    
    testWidgets('nên duy trì trạng thái task khi điều hướng qua lại',
        (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Thêm một task
      await tester.enterText(
        find.byKey(AppKeys.taskTextField),
        'Persistence Test',
      );
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      await tester.pump();
      
      // Hành động: Điều hướng đến detail
      await tester.tap(find.text('Persistence Test'));
      await tester.pumpAndSettle();
      
      // Điều hướng quay lại mà không thay đổi
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      
      // Kiểm tra: Task vẫn phải còn đó
      expect(find.text('Persistence Test'), findsOneWidget);
    });
    
    testWidgets('nên xử lý nhiều lần sửa liên tiếp', (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Thêm task ban đầu
      await tester.enterText(
        find.byKey(AppKeys.taskTextField),
        'Version 1',
      );
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      await tester.pump();
      
      // Hành động & Kiểm tra: Lần sửa thứ nhất
      await tester.tap(find.text('Version 1'));
      await tester.pumpAndSettle();
      
      await tester.enterText(
        find.byKey(AppKeys.detailTitleField),
        'Version 2',
      );
      await tester.tap(find.byKey(AppKeys.detailSaveButton));
      await tester.pumpAndSettle();
      
      expect(find.text('Version 2'), findsOneWidget);
      expect(find.text('Version 1'), findsNothing);
      
      // Hành động & Kiểm tra: Lần sửa thứ hai
      await tester.tap(find.text('Version 2'));
      await tester.pumpAndSettle();
      
      await tester.enterText(
        find.byKey(AppKeys.detailTitleField),
        'Version 3',
      );
      await tester.tap(find.byKey(AppKeys.detailSaveButton));
      await tester.pumpAndSettle();
      
      expect(find.text('Version 3'), findsOneWidget);
      expect(find.text('Version 2'), findsNothing);
    });
    
    testWidgets('nên xử lý chuyển trạng thái hoàn thành task trong luồng tích hợp',
        (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Thêm một task
      await tester.enterText(
        find.byKey(AppKeys.taskTextField),
        'Task to Complete',
      );
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      await tester.pump();
      
      // Hành động: Chuyển trạng thái hoàn thành của task
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      
      // Xác minh checkbox đã được chọn
      var checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, true);
      
      // Điều hướng đến detail và quay lại
      await tester.tap(find.text('Task to Complete'));
      await tester.pumpAndSettle();
      
      // Xác minh trạng thái hiển thị là đã hoàn thành
      expect(find.text('Status: Completed'), findsOneWidget);
      
      // Điều hướng quay lại
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      
      // Kiểm tra: Checkbox vẫn phải được chọn
      checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, true);
    });
    
    testWidgets('nên thêm mô tả và kiểm tra nó được duy trì',
        (tester) async {
      // Chuẩn bị
      await pumpTestApp(tester, const TaskListScreen());
      
      // Thêm một task
      await tester.enterText(
        find.byKey(AppKeys.taskTextField),
        'Task with Description',
      );
      await tester.tap(find.byKey(AppKeys.addTaskButton));
      await tester.pump();
      
      // Hành động: Điều hướng đến detail
      await tester.tap(find.text('Task with Description'));
      await tester.pumpAndSettle();
      
      // Thêm mô tả
      await tester.enterText(
        find.byKey(AppKeys.detailDescriptionField),
        'This is a detailed description',
      );
      
      // Lưu
      await tester.tap(find.byKey(AppKeys.detailSaveButton));
      await tester.pumpAndSettle();
      
      // Kiểm tra: Mô tả nên xuất hiện trong danh sách
      expect(find.text('This is a detailed description'), findsOneWidget);
      
      // Điều hướng quay lại detail để kiểm tra persistence
      await tester.tap(find.text('Task with Description'));
      await tester.pumpAndSettle();
      
      final descriptionField = tester.widget<TextField>(
        find.byKey(AppKeys.detailDescriptionField),
      );
      expect(descriptionField.controller?.text, 
        'This is a detailed description');
    });
  });
}

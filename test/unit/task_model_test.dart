import 'package:flutter_test/flutter_test.dart';
import 'package:lab11/models/task.dart';

/// LAB 11.1 – Unit Testing: Task Model
/// - Unit testing các class Dart thuần
/// - Test các giá trị mặc định
/// - Test các phương thức (toggle)
/// - Mẫu AAA (Chuẩn bị-Hành động-Kiểm tra)

void main() {
  group('Các Test cho Task Model', () {
    test('nên có giá trị mặc định completed là false', () {
      // Chuẩn bị
      const title = 'Test Task';
      
      // Hành động
      final task = Task(title: title);
      
      // Kiểm tra
      expect(task.completed, false);
      expect(task.title, title);
    });
    
    test('nên chuyển trạng thái completed từ false sang true', () {
      // Chuẩn bị
      final task = Task(title: 'Test Task', completed: false);
      
      // Hành động
      final toggledTask = task.toggle();
      
      // Kiểm tra
      expect(task.completed, false); // Task gốc không thay đổi
      expect(toggledTask.completed, true); // Đã chuyển sang true
      expect(toggledTask.id, task.id); // Cùng ID
      expect(toggledTask.title, task.title); // Cùng title
    });
    
    test('nên chuyển trạng thái completed từ true sang false', () {
      // Chuẩn bị
      final task = Task(title: 'Test Task', completed: true);
      
      // Hành động
      final toggledTask = task.toggle();
      
      // Kiểm tra
      expect(task.completed, true); // Task gốc không thay đổi
      expect(toggledTask.completed, false); // Đã chuyển sang false
    });
    
    test('nên toggle hai lần và quay về trạng thái ban đầu', () {
      // Chuẩn bị
      final task = Task(title: 'Test Task', completed: false);
      
      // Hành động
      final toggledOnce = task.toggle();
      final toggledTwice = toggledOnce.toggle();
      
      // Kiểm tra
      expect(task.completed, false); // Trạng thái gốc
      expect(toggledOnce.completed, true); // Toggle lần 1
      expect(toggledTwice.completed, false); // Quay lại false
    });
    
    test('nên tạo task mới với copyWith', () {
      // Chuẩn bị
      final task = Task(
        id: 'test-id',
        title: 'Original Title',
        description: 'Original Description',
      );
      
      // Hành động
      final copiedTask = task.copyWith(
        title: 'Updated Title',
        completed: true,
      );
      
      // Kiểm tra
      expect(copiedTask.id, task.id); // Cùng ID
      expect(copiedTask.title, 'Updated Title'); // Đã cập nhật
      expect(copiedTask.description, 'Original Description'); // Không đổi
      expect(copiedTask.completed, true); // Đã cập nhật
      expect(task.title, 'Original Title'); // Task gốc không đổi
      expect(task.completed, false); // Task gốc không đổi
    });
  });
}

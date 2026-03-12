import 'package:flutter_test/flutter_test.dart';
import 'package:lab11/models/task.dart';
import 'package:lab11/repository/task_repository.dart';

/// LAB 11.1 – Unit Testing: Task Repository
/// 
/// Các bài test cho class TaskRepository.
/// 
/// Demo:
/// - Unit testing tầng dữ liệu
/// - Test các thao tác CRUD
/// - Test không phụ thuộc bên ngoài (lưu trữ trong bộ nhớ)
/// - Mẫu AAA (Chuẩn bị-Hành động-Kiểm tra)
/// 
/// Các test này đảm bảo các thao tác dữ liệu hoạt động đúng trong môi trường cô lập.
void main() {
  group('Các Test cho Task Repository', () {
    late TaskRepository repository;
    
    setUp(() {
      // Tạo repository mới trước mỗi test
      repository = TaskRepository();
    });
    
    test('nên thêm task và tăng số lượng', () {
      // Chuẩn bị
      const title = 'New Task';
      final initialCount = repository.taskCount;
      
      // Hành động
      repository.addTask(title);
      
      // Kiểm tra
      expect(repository.taskCount, initialCount + 1);
      final tasks = repository.getAllTasks();
      expect(tasks.last.title, title);
      expect(tasks.last.completed, false); // Giá trị mặc định
    });
    
    test('nên xóa task và giảm số lượng', () {
      // Chuẩn bị
      repository.addTask('Task 1');
      repository.addTask('Task 2');
      final tasks = repository.getAllTasks();
      final taskToDelete = tasks.first;
      final initialCount = repository.taskCount;
      
      // Hành động
      repository.deleteTask(taskToDelete.id);
      
      // Kiểm tra
      expect(repository.taskCount, initialCount - 1);
      final remainingTasks = repository.getAllTasks();
      expect(remainingTasks, isNot(contains(taskToDelete)));
    });
    
    test('nên cập nhật tiêu đề và trạng thái hoàn thành của task', () {
      // Chuẩn bị
      repository.addTask('Original Title');
      final tasks = repository.getAllTasks();
      final originalTask = tasks.first;
      
      final updatedTask = originalTask.copyWith(
        title: 'Updated Title',
        completed: true,
      );
      
      // Hành động
      repository.updateTask(updatedTask);
      
      // Kiểm tra
      final retrievedTask = repository.getTaskById(originalTask.id);
      expect(retrievedTask, isNotNull);
      expect(retrievedTask!.id, originalTask.id); // Cùng ID
      expect(retrievedTask.title, 'Updated Title'); // Đã cập nhật
      expect(retrievedTask.completed, true); // Đã cập nhật
    });
    
    test('nên lấy task theo ID', () {
      // Chuẩn bị
      repository.addTask('Test Task');
      final tasks = repository.getAllTasks();
      final addedTask = tasks.first;
      
      // Hành động
      final retrievedTask = repository.getTaskById(addedTask.id);
      
      // Kiểm tra
      expect(retrievedTask, isNotNull);
      expect(retrievedTask!.id, addedTask.id);
      expect(retrievedTask.title, addedTask.title);
    });
    
    test('nên trả về null cho ID không tồn tại', () {
      // Chuẩn bị
      const nonExistentId = 'non-existent-id';
      
      // Hành động
      final task = repository.getTaskById(nonExistentId);
      
      // Kiểm tra
      expect(task, isNull);
    });
    
    test('nên seed tasks và thay thế các task hiện tại', () {
      // Chuẩn bị
      repository.addTask('Existing Task');
      final seedTasks = [
        Task(id: 'seed-1', title: 'Seed Task 1'),
        Task(id: 'seed-2', title: 'Seed Task 2'),
      ];
      
      // Hành động
      repository.seedTasks(seedTasks);
      
      // Kiểm tra
      expect(repository.taskCount, 2);
      final tasks = repository.getAllTasks();
      expect(tasks[0].id, 'seed-1');
      expect(tasks[1].id, 'seed-2');
    });
    
    test('nên xóa tất cả các task', () {
      // Chuẩn bị
      repository.addTask('Task 1');
      repository.addTask('Task 2');
      repository.addTask('Task 3');
      expect(repository.taskCount, 3);
      
      // Hành động
      repository.clear();
      
      // Kiểm tra
      expect(repository.taskCount, 0);
      expect(repository.getAllTasks(), isEmpty);
    });
    
    test('nên trả về danh sách không thể sửa đổi từ getAllTasks', () {
      // Chuẩn bị
      repository.addTask('Task 1');
      
      // Hành động
      final tasks = repository.getAllTasks();
      
      // Kiểm tra
      expect(() => tasks.add(Task(title: 'Invalid')), throwsUnsupportedError);
    });
  });
}

# HƯỚNG DẪN CHI TIẾT CÁC FILE TEST
# LAB 11 – TESTING & DEBUGGING IN FLUTTER

---

## MỤC LỤC

1. [Giới thiệu tổng quan](#1-giới-thiệu-tổng-quan)
2. [Cấu trúc thư mục Test](#2-cấu-trúc-thư-mục-test)
3. [File Helper Tests](#3-file-helper-tests)
4. [Unit Tests](#4-unit-tests)
5. [Widget Tests](#5-widget-tests)
6. [Cách chạy Tests](#6-cách-chạy-tests)
7. [Các API Testing quan trọng](#7-các-api-testing-quan-trọng)

---

## 1. GIỚI THIỆU TỔNG QUAN

### Mục đích của Test Suite

Test suite trong Lab 11 được thiết kế để minh họa đầy đủ các loại testing trong Flutter:

- **Unit Tests**: Test logic nghiệp vụ (Model, Repository)
- **Widget Tests**: Test UI components và tương tác người dùng
- **Navigation Tests**: Test điều hướng giữa các màn hình
- **Integration Tests**: Test luồng người dùng hoàn chỉnh

### Testing Pyramid

```
         /\
        /IT\       Integration Tests (10%) - Ít test, scope rộng
       /____\
      /      \     Widget Tests (20%) - Test UI components
     / Widget \
    /__________\
   /            \  Unit Tests (70%) - Nhiều test, chạy nhanh
  /    Unit      \
 /________________\
```

### AAA Pattern

Tất cả test cases đều tuân theo **AAA Pattern**:

- **Arrange** (Chuẩn bị): Setup data và môi trường test
- **Act** (Hành động): Thực hiện action cần test
- **Assert** (Kiểm tra): Verify kết quả

---

## 2. CẤU TRÚC THƯ MỤC TEST

```
test/
├── helpers/                      # Các file hỗ trợ cho tests
│   ├── test_app.dart            # Wrapper MaterialApp cho widget tests
│   └── seeded_test_app.dart     # Wrapper với data có sẵn
│
├── unit/                        # Unit Tests
│   ├── task_model_test.dart     # Test Task model
│   └── task_repository_test.dart # Test TaskRepository
│
└── widget/                      # Widget Tests & Integration Tests
    ├── task_list_widget_test.dart    # Test TaskListScreen widgets
    ├── task_navigation_test.dart     # Test navigation
    └── task_integration_test.dart    # Test luồng hoàn chỉnh
```

---

## 3. FILE HELPER TESTS

### 3.1. `test/helpers/test_app.dart`

#### **Chức năng**

Cung cấp widget wrapper để test các screens với Provider setup đầy đủ.

#### **Cách hoạt động**

**Class `TestApp`:**

```dart
class TestApp extends StatelessWidget {
  final Widget child;
  final TaskRepository? repository;
  
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskProvider(repository ?? TaskRepository()),
      child: MaterialApp(
        home: child,
      ),
    );
  }
}
```

**Giải thích:**

- Wrap widget cần test trong `MaterialApp` (bắt buộc cho widget tests)
- Setup `ChangeNotifierProvider` với fresh `TaskProvider`
- Có thể inject custom repository để test với data có sẵn

**Function `pumpTestApp()`:**

```dart
Future<void> pumpTestApp(
  WidgetTester tester,
  Widget child,
) async {
  await tester.pumpWidget(TestApp(child: child));
}
```

**Giải thích:**

- Helper function để gọi nhanh
- Sử dụng: `await pumpTestApp(tester, TaskListScreen());`

#### **Được sử dụng trong**

- `task_list_widget_test.dart`
- `task_integration_test.dart`

#### **Tại sao cần file này?**

✅ **Tránh code lặp lại**: Không phải viết MaterialApp + Provider setup trong mỗi test  
✅ **Consistent setup**: Tất cả tests dùng cùng một cấu hình  
✅ **Isolated state**: Mỗi test có fresh repository riêng

---

### 3.2. `test/helpers/seeded_test_app.dart`

#### **Chức năng**

Tương tự `test_app.dart` nhưng cho phép seed data có sẵn vào repository.

#### **Cách hoạt động**

**Function `pumpSeededTestApp()`:**

```dart
Future<void> pumpSeededTestApp(
  WidgetTester tester,
  Widget child,
  List<Task> seedTasks,
) async {
  // Create repository and add seed tasks
  final repository = TaskRepository();
  for (var task in seedTasks) {
    repository.addTaskObject(task);
  }
  
  // Pump with seeded repository
  await tester.pumpWidget(TestApp(
    child: child,
    repository: repository,
  ));
}
```

**Giải thích:**

- Tạo repository mới
- Add tất cả seed tasks vào repository
- Inject repository đã có data vào TestApp

**Function `createSampleTasks()`:**

```dart
List<Task> createSampleTasks({int count = 3}) {
  return List.generate(
    count,
    (index) => Task(
      id: 'sample-task-${index + 1}',
      title: 'Sample Task ${index + 1}',
    ),
  );
}
```

**Giải thích:**

- Helper để tạo nhanh nhiều sample tasks
- Sử dụng khi cần test với nhiều tasks

#### **Được sử dụng trong**

- `task_navigation_test.dart` (cần task có sẵn để test navigation)

#### **Tại sao cần file này?**

✅ **Tiết kiệm thời gian**: Không cần add tasks qua UI trong mỗi test  
✅ **Test scenarios phức tạp**: Dễ dàng setup nhiều tasks với data cụ thể  
✅ **Consistent test data**: Seed data giống nhau cho các tests

---

## 4. UNIT TESTS

### 4.1. `test/unit/task_model_test.dart`

#### **Chức năng**

Test business logic của **Task model** - model chứa thông tin về một task.

#### **File được test**

`lib/models/task.dart`

**Class Task:**

```dart
class Task {
  final String id;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final bool completed;  // Default: false
  
  Task toggle() {
    return copyWith(completed: !completed);
  }
  
  Task copyWith({...}) { ... }
}
```

#### **Các test cases**

##### **Test 1: Default values**

```dart
test('should have default completed value as false', () {
  // Arrange
  const title = 'Test Task';
  
  // Act
  final task = Task(title: title);
  
  // Assert
  expect(task.completed, false);
  expect(task.title, title);
});
```

**Mục đích:** Verify rằng `completed` default là `false`  
**Quan trọng vì:** Default values là một phần của business logic

##### **Test 2: Toggle completed (false → true)**

```dart
test('should toggle completed from false to true', () {
  // Arrange
  final task = Task(title: 'Test Task', completed: false);
  
  // Act
  final toggledTask = task.toggle();
  
  // Assert
  expect(task.completed, false);        // Original unchanged
  expect(toggledTask.completed, true);  // Toggled to true
  expect(toggledTask.id, task.id);      // Same ID
  expect(toggledTask.title, task.title); // Same title
});
```

**Mục đích:** Test method `toggle()` chuyển false → true  
**Immutability check:** Original task không thay đổi (functional programming)

##### **Test 3: Toggle completed (true → false)**

```dart
test('should toggle completed from true to false', () {
  // Arrange
  final task = Task(title: 'Test Task', completed: true);
  
  // Act
  final toggledTask = task.toggle();
  
  // Assert
  expect(task.completed, true);          // Original unchanged
  expect(toggledTask.completed, false);  // Toggled to false
});
```

**Mục đích:** Test toggle ngược lại (true → false)  
**Đảm bảo:** Logic hoạt động cả 2 chiều

##### **Test 4: Toggle twice (back to original)**

```dart
test('should toggle twice and return to original state', () {
  // Arrange
  final task = Task(title: 'Test Task', completed: false);
  
  // Act
  final toggledOnce = task.toggle();
  final toggledTwice = toggledOnce.toggle();
  
  // Assert
  expect(task.completed, false);        // Original
  expect(toggledOnce.completed, true);   // After first toggle
  expect(toggledTwice.completed, false); // Back to original
});
```

**Mục đích:** Test idempotency - toggle 2 lần quay về trạng thái ban đầu  
**Đảm bảo:** Không có side effects

##### **Test 5: copyWith method**

```dart
test('should create task with copyWith', () {
  // Arrange
  final task = Task(
    id: 'test-id',
    title: 'Original Title',
    description: 'Original Description',
  );
  
  // Act
  final copiedTask = task.copyWith(
    title: 'Updated Title',
    completed: true,
  );
  
  // Assert
  expect(copiedTask.id, task.id);                    // Same ID
  expect(copiedTask.title, 'Updated Title');         // Updated
  expect(copiedTask.description, 'Original Description'); // Unchanged
  expect(copiedTask.completed, true);                // Updated
  expect(task.title, 'Original Title');              // Original unchanged
});
```

**Mục đích:** Test `copyWith()` pattern (immutable updates)  
**Verify:**
- Chỉ fields được specify mới thay đổi
- Fields khác giữ nguyên
- Original object không bị modify

##### **Test 6: Unique ID generation**

```dart
test('should generate unique IDs when not provided', () {
  // Arrange & Act
  final task1 = Task(title: 'Task 1');
  final task2 = Task(title: 'Task 2');
  
  // Assert
  expect(task1.id, isNotEmpty);
  expect(task2.id, isNotEmpty);
  expect(task1.id, isNot(equals(task2.id)));
});
```

**Mục đích:** Verify UUID generation hoạt động đúng  
**Đảm bảo:** Mỗi task có ID unique

#### **Cách chạy**

```bash
# Chạy tất cả tests trong file
flutter test test/unit/task_model_test.dart

# Chạy 1 test cụ thể (theo tên)
flutter test test/unit/task_model_test.dart --name "should toggle"

# Chạy với output verbose
flutter test test/unit/task_model_test.dart --verbose
```

#### **Kết quả mong đợi**

```
00:02 +6: All tests passed!
```

- **6 tests**: Tất cả pass
- **~2 giây**: Unit tests rất nhanh

---

### 4.2. `test/unit/task_repository_test.dart`

#### **Chức năng**

Test **Data Layer** - các CRUD operations trong TaskRepository.

#### **File được test**

`lib/repository/task_repository.dart`

**Class TaskRepository:**

```dart
class TaskRepository {
  final List<Task> _tasks = [];
  
  List<Task> getAllTasks() => List.unmodifiable(_tasks);
  
  void addTask(String title) {
    _tasks.add(Task(title: title));
  }
  
  void updateTask(Task task) { ... }
  
  void deleteTask(String id) { ... }
  
  Task? getTaskById(String id) { ... }
  
  int get taskCount => _tasks.length;
}
```

#### **Các test cases**

##### **Setup và Teardown**

```dart
late TaskRepository repository;

setUp(() {
  // Chạy trước mỗi test
  repository = TaskRepository();
});
```

**Giải thích:**
- `setUp()`: Chạy trước mỗi test
- Tạo fresh repository → mỗi test isolated
- Không có shared state giữa các tests

##### **Test 1: Add task**

```dart
test('should add task and increase count', () {
  // Arrange
  const title = 'New Task';
  final initialCount = repository.taskCount;
  
  // Act
  repository.addTask(title);
  
  // Assert
  expect(repository.taskCount, initialCount + 1);
  final tasks = repository.getAllTasks();
  expect(tasks.last.title, title);
  expect(tasks.last.completed, false); // Default value
});
```

**Mục đích:** Test thêm task vào repository  
**Verify:**
- Task count tăng lên 1
- Task được add vào cuối list
- Task có default completed = false

##### **Test 2: Delete task**

```dart
test('should delete task and decrease count', () {
  // Arrange
  repository.addTask('Task 1');
  repository.addTask('Task 2');
  final tasks = repository.getAllTasks();
  final taskToDelete = tasks.first;
  final initialCount = repository.taskCount;
  
  // Act
  repository.deleteTask(taskToDelete.id);
  
  // Assert
  expect(repository.taskCount, initialCount - 1);
  final remainingTasks = repository.getAllTasks();
  expect(remainingTasks, isNot(contains(taskToDelete)));
});
```

**Mục đích:** Test xóa task  
**Verify:**
- Task count giảm 1
- Task không còn trong list

##### **Test 3: Update task**

```dart
test('should update task title and completed status', () {
  // Arrange
  repository.addTask('Original Title');
  final tasks = repository.getAllTasks();
  final originalTask = tasks.first;
  
  final updatedTask = originalTask.copyWith(
    title: 'Updated Title',
    completed: true,
  );
  
  // Act
  repository.updateTask(updatedTask);
  
  // Assert
  final retrievedTask = repository.getTaskById(originalTask.id);
  expect(retrievedTask, isNotNull);
  expect(retrievedTask!.id, originalTask.id);
  expect(retrievedTask.title, 'Updated Title');
  expect(retrievedTask.completed, true);
});
```

**Mục đích:** Test cập nhật task  
**Verify:**
- Task được update đúng
- ID không thay đổi
- Có thể retrieve task sau khi update

##### **Test 4: Get task by ID**

```dart
test('should get task by ID', () {
  // Arrange
  repository.addTask('Test Task');
  final tasks = repository.getAllTasks();
  final addedTask = tasks.first;
  
  // Act
  final retrievedTask = repository.getTaskById(addedTask.id);
  
  // Assert
  expect(retrievedTask, isNotNull);
  expect(retrievedTask!.id, addedTask.id);
  expect(retrievedTask.title, addedTask.title);
});
```

**Mục đích:** Test tìm task theo ID  
**Verify:** Task được tìm thấy và data chính xác

##### **Test 5: Non-existent task**

```dart
test('should return null for non-existent task ID', () {
  // Arrange
  const nonExistentId = 'non-existent-id';
  
  // Act
  final task = repository.getTaskById(nonExistentId);
  
  // Assert
  expect(task, isNull);
});
```

**Mục đích:** Test edge case - ID không tồn tại  
**Verify:** Trả về null (không crash)

##### **Test 6: Get all tasks**

```dart
test('should return all tasks', () {
  // Arrange
  repository.addTask('Task 1');
  repository.addTask('Task 2');
  repository.addTask('Task 3');
  
  // Act
  final tasks = repository.getAllTasks();
  
  // Assert
  expect(tasks.length, 3);
  expect(tasks[0].title, 'Task 1');
  expect(tasks[1].title, 'Task 2');
  expect(tasks[2].title, 'Task 3');
});
```

**Mục đích:** Test lấy tất cả tasks  
**Verify:** 
- Đúng số lượng
- Đúng thứ tự
- Đủ data

##### **Test 7: Task count**

```dart
test('should track task count correctly', () {
  // Arrange & Act
  expect(repository.taskCount, 0);
  
  repository.addTask('Task 1');
  expect(repository.taskCount, 1);
  
  repository.addTask('Task 2');
  expect(repository.taskCount, 2);
  
  final tasks = repository.getAllTasks();
  repository.deleteTask(tasks.first.id);
  expect(repository.taskCount, 1);
});
```

**Mục đích:** Test counter logic  
**Verify:** taskCount accurate sau mỗi operation

#### **Cách chạy**

```bash
# Chạy tất cả tests trong file
flutter test test/unit/task_repository_test.dart

# Chạy tests với pattern
flutter test test/unit/task_repository_test.dart --name "should add"

# Chạy tất cả unit tests
flutter test test/unit/
```

#### **Kết quả mong đợi**

```
00:02 +7: All tests passed!
```

---

## 5. WIDGET TESTS

### 5.1. `test/widget/task_list_widget_test.dart`

#### **Chức năng**

Test **UI components** và **user interactions** của TaskListScreen.

#### **File được test**

`lib/screens/task_list_screen.dart` và các widgets con:
- `TaskInputBar`
- `EmptyTaskState`
- `TaskListView`
- `TaskTile`

#### **Các test cases**

##### **Test 1: Empty state**

```dart
testWidgets('should display empty state when no tasks', (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  
  // Act
  // (no action needed)
  
  // Assert
  expect(find.text('No tasks yet. Add one!'), findsOneWidget);
  expect(find.byKey(AppKeys.emptyStateText), findsOneWidget);
});
```

**Mục đích:** Test UI khi chưa có task nào  
**API sử dụng:**
- `pumpTestApp()`: Render widget
- `find.text()`: Tìm widget theo text
- `find.byKey()`: Tìm widget theo Key
- `findsOneWidget`: Matcher - tìm thấy đúng 1 widget

##### **Test 2: Add task**

```dart
testWidgets('should add task when user enters text and taps add', 
    (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  expect(find.text('No tasks yet. Add one!'), findsOneWidget);
  
  // Act
  await tester.enterText(
    find.byKey(AppKeys.taskTextField),
    'My First Task',
  );
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Assert
  expect(find.text('My First Task'), findsOneWidget);
  expect(find.text('No tasks yet. Add one!'), findsNothing);
  expect(find.byKey(AppKeys.taskListView), findsOneWidget);
});
```

**Mục đích:** Test thêm task qua UI  
**API sử dụng:**
- `tester.enterText()`: Nhập text vào TextField
- `tester.tap()`: Tap vào button
- `tester.pump()`: Rebuild widget sau state change
- `findsNothing`: Matcher - không tìm thấy widget

**Giải thích từng bước:**

1. **Arrange**: Render màn hình, verify empty state
2. **Act**: 
   - Enter text "My First Task" vào TextField
   - Tap button Add
   - Pump để rebuild UI
3. **Assert**:
   - Task mới hiển thị
   - Empty state biến mất
   - TaskListView xuất hiện

##### **Test 3: Multiple tasks**

```dart
testWidgets('should display multiple tasks', (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  
  // Act - Add first task
  await tester.enterText(find.byKey(AppKeys.taskTextField), 'Task One');
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Act - Add second task
  await tester.enterText(find.byKey(AppKeys.taskTextField), 'Task Two');
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Assert
  expect(find.text('Task One'), findsOneWidget);
  expect(find.text('Task Two'), findsOneWidget);
  expect(find.text('No tasks yet. Add one!'), findsNothing);
});
```

**Mục đích:** Test thêm nhiều tasks  
**Verify:** Cả 2 tasks đều hiển thị

##### **Test 4: Clear input field**

```dart
testWidgets('should clear input field after adding task', (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  
  // Act
  await tester.enterText(find.byKey(AppKeys.taskTextField), 'Test Task');
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Assert
  final textField = tester.widget<TextField>(
    find.byKey(AppKeys.taskTextField),
  );
  expect(textField.controller?.text, isEmpty);
});
```

**Mục đích:** Test UX - input field tự động clear sau khi add  
**API sử dụng:**
- `tester.widget<TextField>()`: Lấy widget instance
- Truy cập controller.text để check value

##### **Test 5: Empty title validation**

```dart
testWidgets('should not add task with empty title', (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  
  // Act - Tap add without entering text
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Assert
  expect(find.text('No tasks yet. Add one!'), findsOneWidget);
});
```

**Mục đích:** Test validation - không add task rỗng  
**Verify:** Empty state vẫn hiển thị

##### **Test 6: Delete task**

```dart
testWidgets('should delete task when delete button is tapped', 
    (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  await tester.enterText(find.byKey(AppKeys.taskTextField), 'Task to Delete');
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Verify task exists
  expect(find.text('Task to Delete'), findsOneWidget);
  
  // Act - Tap delete button
  await tester.tap(find.byIcon(Icons.delete));
  await tester.pump();
  
  // Assert
  expect(find.text('Task to Delete'), findsNothing);
  expect(find.text('No tasks yet. Add one!'), findsOneWidget);
});
```

**Mục đích:** Test xóa task  
**API sử dụng:**
- `find.byIcon()`: Tìm widget theo Icon

##### **Test 7: Toggle task completion**

```dart
testWidgets('should toggle task completion when checkbox tapped',
    (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  await tester.enterText(find.byKey(AppKeys.taskTextField), 'Task to Toggle');
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Act - Tap checkbox
  await tester.tap(find.byType(Checkbox));
  await tester.pump();
  
  // Assert
  final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
  expect(checkbox.value, true);
});
```

**Mục đích:** Test toggle completed status  
**API sử dụng:**
- `find.byType()`: Tìm widget theo Type
- Verify checkbox.value = true

#### **Cách chạy**

```bash
# Chạy tất cả tests trong file
flutter test test/widget/task_list_widget_test.dart

# Chạy test cụ thể
flutter test test/widget/task_list_widget_test.dart --name "should add task"

# Chạy với plain name
flutter test test/widget/task_list_widget_test.dart --plain-name "empty state"
```

#### **Kết quả mong đợi**

```
00:05 +7: All tests passed!
```

- **~5 giây**: Chậm hơn unit tests (cần render widgets)

---

### 5.2. `test/widget/task_navigation_test.dart`

#### **Chức năng**

Test **navigation** giữa TaskListScreen và TaskDetailScreen.

#### **File được test**

- `lib/screens/task_list_screen.dart`
- `lib/screens/task_detail_screen.dart`
- Navigation flow

#### **Các test cases**

##### **Test 1: Navigate to Detail**

```dart
testWidgets('should navigate to Task Detail when task is tapped', 
    (tester) async {
  // Arrange - Seed repository với 1 task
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
  
  // Verify task visible in list
  expect(find.text('Test Task for Navigation'), findsOneWidget);
  
  // Act - Tap task tile
  await tester.tap(find.byKey(AppKeys.taskTile(seedTask.id)));
  await tester.pumpAndSettle();
  
  // Assert - Verify on Detail screen
  expect(find.text('Task Detail'), findsOneWidget); // AppBar title
  expect(find.byKey(AppKeys.detailTitleField), findsOneWidget);
  expect(find.byKey(AppKeys.detailSaveButton), findsOneWidget);
  
  // Verify task data displayed
  final titleField = tester.widget<TextField>(
    find.byKey(AppKeys.detailTitleField),
  );
  expect(titleField.controller?.text, 'Test Task for Navigation');
});
```

**Mục đích:** Test navigation từ List → Detail  
**API quan trọng:**
- `pumpSeededTestApp()`: Render với data có sẵn
- `tester.pumpAndSettle()`: **Chờ tất cả animations hoàn thành**

**Tại sao cần `pumpAndSettle()`?**

```dart
// ❌ SAI
await tester.tap(find.text('Task'));
await tester.pump(); // Chỉ rebuild 1 frame
expect(find.text('Task Detail'), findsOneWidget); // FAIL - animation chưa xong

// ✅ ĐÚNG
await tester.tap(find.text('Task'));
await tester.pumpAndSettle(); // Đợi navigation animation xong
expect(find.text('Task Detail'), findsOneWidget); // PASS
```

**Giải thích từng bước:**

1. **Arrange**:
   - Tạo seed task với ID, title, description
   - Pump app với seeded data
   - Verify task hiển thị trong list

2. **Act**:
   - Tap vào task tile (tìm theo Key với task ID)
   - `pumpAndSettle()` - đợi navigation animation

3. **Assert**:
   - Check AppBar title = "Task Detail"
   - Check các widgets đặc trưng của Detail screen
   - Verify data được truyền đúng (check TextField controller)

##### **Test 2: Navigate Back**

```dart
testWidgets('should navigate back to Task List when back button is pressed',
    (tester) async {
  // Arrange
  final seedTask = Task(
    id: 'test-task-2',
    title: 'Back Navigation Test',
  );
  
  await pumpSeededTestApp(tester, const TaskListScreen(), [seedTask]);
  
  // Navigate to detail
  await tester.tap(find.byKey(AppKeys.taskTile(seedTask.id)));
  await tester.pumpAndSettle();
  
  // Verify on detail screen
  expect(find.text('Task Detail'), findsOneWidget);
  
  // Act - Tap back button
  await tester.tap(find.byIcon(Icons.arrow_back));
  await tester.pumpAndSettle();
  
  // Assert - Verify back on list screen
  expect(find.text('Task List'), findsOneWidget);
  expect(find.text('Back Navigation Test'), findsOneWidget);
});
```

**Mục đích:** Test navigation Detail → List (back button)  
**Verify:** Quay về list screen, task vẫn còn

##### **Test 3: Correct task in multiple tasks**

```dart
testWidgets('should display correct task when multiple tasks exist',
    (tester) async {
  // Arrange
  final tasks = createSampleTasks(count: 3);
  
  await pumpSeededTestApp(tester, const TaskListScreen(), tasks);
  
  // Act - Tap second task
  await tester.tap(find.byKey(AppKeys.taskTile(tasks[1].id)));
  await tester.pumpAndSettle();
  
  // Assert - Verify correct task displayed
  final titleField = tester.widget<TextField>(
    find.byKey(AppKeys.detailTitleField),
  );
  expect(titleField.controller?.text, 'Sample Task 2');
});
```

**Mục đích:** Test navigation với nhiều tasks  
**Verify:** Tap đúng task → hiển thị đúng data

#### **Cách chạy**

```bash
# Chạy tất cả navigation tests
flutter test test/widget/task_navigation_test.dart

# Chạy test cụ thể
flutter test test/widget/task_navigation_test.dart --name "navigate to Detail"
```

#### **Kết quả mong đợi**

```
00:06 +3: All tests passed!
```

---

### 5.3. `test/widget/task_integration_test.dart`

#### **Chức năng**

Test **end-to-end user flows** - luồng người dùng hoàn chỉnh qua nhiều màn hình.

#### **File được test**

Toàn bộ app:
- TaskListScreen
- TaskDetailScreen
- TaskProvider (state management)
- TaskRepository (data layer)
- Task model (business logic)

#### **Các test cases**

##### **Test 1: Full task lifecycle**

```dart
testWidgets('should complete full task lifecycle: add, edit, save, verify',
    (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  expect(find.text('No tasks yet. Add one!'), findsOneWidget);
  
  // ===== STEP 1: Add Task =====
  await tester.enterText(
    find.byKey(AppKeys.taskTextField),
    'Original Title',
  );
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Verify task added
  expect(find.text('Original Title'), findsOneWidget);
  
  // ===== STEP 2: Navigate to Detail =====
  await tester.tap(find.text('Original Title'));
  await tester.pumpAndSettle();
  
  // Verify on detail screen
  expect(find.text('Task Detail'), findsOneWidget);
  expect(find.byKey(AppKeys.detailTitleField), findsOneWidget);
  
  // ===== STEP 3: Edit Title =====
  await tester.enterText(
    find.byKey(AppKeys.detailTitleField),
    'Updated Title',
  );
  
  // ===== STEP 4: Save Changes =====
  await tester.tap(find.byKey(AppKeys.detailSaveButton));
  await tester.pumpAndSettle();
  
  // ===== STEP 5: Verify Updated =====
  expect(find.text('Task List'), findsOneWidget); // Back on list
  expect(find.text('Updated Title'), findsOneWidget); // Updated
  expect(find.text('Original Title'), findsNothing); // Old title gone
});
```

**Mục đích:** Test full journey: Add → Navigate → Edit → Save → Verify  
**Scope:** Test tất cả layers hoạt động cùng nhau

**Breakdown từng step:**

**STEP 1: Add Task**
- User nhập title
- Tap Add button
- Task xuất hiện trong list

**STEP 2: Navigate to Detail**
- User tap vào task
- Navigation animation chạy
- Detail screen hiển thị

**STEP 3: Edit Title**
- User sửa title trong Detail screen
- State chưa được save (chỉ trong TextField)

**STEP 4: Save Changes**
- User tap Save button
- Provider.updateTask() được gọi
- Repository cập nhật data
- Navigation về List screen

**STEP 5: Verify**
- Check đã về List screen
- Check title mới hiển thị
- Check title cũ không còn

**Các layers được test:**

✅ **UI Layer**: TextField, Button interactions  
✅ **State Layer**: Provider state management  
✅ **Data Layer**: Repository CRUD operations  
✅ **Model Layer**: Task model logic  
✅ **Navigation**: Screen transitions

##### **Test 2: State persistence**

```dart
testWidgets('should persist task state when navigating back and forth',
    (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  
  // Add a task
  await tester.enterText(find.byKey(AppKeys.taskTextField), 'Persistence Test');
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Act - Navigate to detail
  await tester.tap(find.text('Persistence Test'));
  await tester.pumpAndSettle();
  
  // Navigate back WITHOUT changes
  await tester.tap(find.byIcon(Icons.arrow_back));
  await tester.pumpAndSettle();
  
  // Assert - Task should still be there
  expect(find.text('Persistence Test'), findsOneWidget);
});
```

**Mục đích:** Test state không bị mất khi navigate  
**Verify:**
- Task vẫn còn sau khi navigate back
- No data loss

##### **Test 3: Multiple edits**

```dart
testWidgets('should handle multiple edits in sequence', (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  
  // Add initial task
  await tester.enterText(find.byKey(AppKeys.taskTextField), 'Version 1');
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // ===== FIRST EDIT =====
  await tester.tap(find.text('Version 1'));
  await tester.pumpAndSettle();
  
  await tester.enterText(find.byKey(AppKeys.detailTitleField), 'Version 2');
  await tester.tap(find.byKey(AppKeys.detailSaveButton));
  await tester.pumpAndSettle();
  
  expect(find.text('Version 2'), findsOneWidget);
  expect(find.text('Version 1'), findsNothing);
  
  // ===== SECOND EDIT =====
  await tester.tap(find.text('Version 2'));
  await tester.pumpAndSettle();
  
  await tester.enterText(find.byKey(AppKeys.detailTitleField), 'Version 3');
  await tester.tap(find.byKey(AppKeys.detailSaveButton));
  await tester.pumpAndSettle();
  
  expect(find.text('Version 3'), findsOneWidget);
  expect(find.text('Version 2'), findsNothing);
});
```

**Mục đích:** Test multiple sequential edits  
**Verify:**
- Mỗi edit update đúng
- Không có data leakage giữa các edits

##### **Test 4: Toggle in integration flow**

```dart
testWidgets('should handle task completion toggle in integration flow',
    (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  
  // Add a task
  await tester.enterText(find.byKey(AppKeys.taskTextField), 'Task to Complete');
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Act - Toggle completion
  await tester.tap(find.byType(Checkbox));
  await tester.pump();
  
  // Assert - Checkbox checked
  var checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
  expect(checkbox.value, true);
  
  // Act - Toggle again
  await tester.tap(find.byType(Checkbox));
  await tester.pump();
  
  // Assert - Checkbox unchecked
  checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
  expect(checkbox.value, false);
});
```

**Mục đích:** Test toggle functionality trong integration flow  
**Verify:** Toggle hoạt động đúng trong real usage

#### **Cách chạy**

```bash
# Chạy tất cả integration tests
flutter test test/widget/task_integration_test.dart

# Chạy test cụ thể
flutter test test/widget/task_integration_test.dart --name "full task lifecycle"

# Chạy tất cả widget tests (bao gồm integration)
flutter test test/widget/
```

#### **Kết quả mong đợi**

```
00:08 +4: All tests passed!
```

- **~8 giây**: Chậm nhất vì test nhiều screens và interactions

---

## 6. CÁCH CHẠY TESTS

### 6.1. Các lệnh cơ bản

#### **Chạy tất cả tests**

```bash
flutter test
```

**Kết quả:**

```
00:12 +20: All tests passed!
```

- Chạy tất cả tests trong thư mục `test/`
- Tổng: 20 tests
- Thời gian: ~12 giây

#### **Chạy test của 1 file**

```bash
flutter test test/unit/task_model_test.dart
```

#### **Chạy tests trong 1 folder**

```bash
# Tất cả unit tests
flutter test test/unit/

# Tất cả widget tests
flutter test test/widget/
```

#### **Chạy test theo tên**

```bash
# Tìm tests có chứa "toggle" trong tên
flutter test --name "toggle"

# Tìm tests có chứa "should add"
flutter test --name "should add"
```

#### **Chạy test với pattern**

```bash
# Chạy tất cả tests về navigation
flutter test --name "navigate"

# Chạy tất cả tests về delete
flutter test --name "delete"
```

### 6.2. Options hữu ích

#### **Verbose mode**

```bash
flutter test --verbose
```

- Hiển thị output chi tiết
- Show tất cả logs
- Useful khi debug test failures

#### **Coverage report**

```bash
flutter test --coverage
```

- Generate coverage report
- Output: `coverage/lcov.info`
- Xem % code được test

#### **Watch mode** (auto-rerun)

```bash
# Cần package: flutter_test_runner
flutter test --watch
```

- Auto rerun tests khi có file thay đổi
- Useful khi developing tests

#### **Run trong debug mode**

```bash
flutter test --debug
```

- Cho phép attach debugger
- Set breakpoints trong tests

### 6.3. Chạy từ VS Code

#### **Cách 1: Run button**

1. Mở file test
2. Click icon ▶️ bên cạnh test case
3. Chọn "Run" hoặc "Debug"

#### **Cách 2: Command Palette**

1. `Ctrl+Shift+P` → "Flutter: Run Tests"
2. Chọn test file muốn chạy

#### **Cách 3: Test Explorer**

1. Mở Test Explorer panel
2. Click vào test muốn chạy
3. View kết quả trong panel

### 6.4. Shortcuts trong VS Code

- **Chạy test hiện tại**: `Ctrl+Shift+,`
- **Chạy tất cả tests**: Custom keybind
- **Debug test**: Breakpoint + F5

---

## 7. CÁC API TESTING QUAN TRỌNG

### 7.1. Test APIs cơ bản

#### **`test()` - Định nghĩa test case**

```dart
test('description of what is being tested', () {
  // Test code here
});
```

**Ví dụ:**

```dart
test('should return true when input is valid', () {
  expect(isValid('test'), true);
});
```

#### **`group()` - Nhóm tests liên quan**

```dart
group('User Authentication', () {
  test('should login successfully with valid credentials', () { });
  test('should fail login with invalid password', () { });
});
```

**Lợi ích:** 
- Organize tests
- Shared setup/teardown
- Better output formatting

#### **`setUp()` và `tearDown()`**

```dart
group('Database Tests', () {
  late Database db;
  
  setUp(() {
    // Chạy TRƯỚC mỗi test
    db = Database();
  });
  
  tearDown(() {
    // Chạy SAU mỗi test
    db.close();
  });
  
  test('should insert record', () {
    db.insert('data');
    expect(db.count, 1);
  });
});
```

**Use cases:**
- Setup test data
- Initialize resources
- Clean up after test

#### **`setUpAll()` và `tearDownAll()`**

```dart
group('Expensive Setup Tests', () {
  setUpAll(() {
    // Chạy 1 lần TRƯỚC tất cả tests
    initializeExpensiveResource();
  });
  
  tearDownAll(() {
    // Chạy 1 lần SAU tất cả tests
    cleanupExpensiveResource();
  });
});
```

**Use cases:**
- Database connections
- File system setup
- Network mocking

### 7.2. Widget Testing APIs

#### **`testWidgets()` - Định nghĩa widget test**

```dart
testWidgets('description of widget behavior', (WidgetTester tester) async {
  // Test code with tester
});
```

**Tham số:** `WidgetTester tester` - object để interact với widgets

#### **`tester.pumpWidget()` - Render widget**

```dart
await tester.pumpWidget(
  MaterialApp(
    home: MyWidget(),
  ),
);
```

**Lưu ý:** 
- Widget test cần wrap trong MaterialApp
- `await` vì là async operation

#### **`tester.pump()` - Rebuild widget**

```dart
// Trigger state change
setState(() { counter++; });

// Rebuild widget tree
await tester.pump();

// Now you can verify updated UI
expect(find.text('1'), findsOneWidget);
```

**Khi nào dùng:**
- Sau khi tap button
- Sau khi state change
- Rebuild 1 frame

**Optional duration:**

```dart
await tester.pump(Duration(seconds: 1));
```

#### **`tester.pumpAndSettle()` - Đợi animations**

```dart
// Tap button that triggers navigation
await tester.tap(find.text('Next'));

// Wait for navigation animation
await tester.pumpAndSettle();

// Now we're on the next screen
expect(find.text('Next Screen'), findsOneWidget);
```

**Khi nào dùng:**
- Navigation
- Animated transitions
- Any async animations

**Timeout:**

```dart
await tester.pumpAndSettle(Duration(seconds: 5));
```

### 7.3. Finder APIs

#### **`find.text()` - Tìm theo text**

```dart
expect(find.text('Hello World'), findsOneWidget);
```

#### **`find.byKey()` - Tìm theo Key**

```dart
expect(find.byKey(Key('my_button')), findsOneWidget);

// Với ValueKey
expect(find.byKey(ValueKey('task-123')), findsOneWidget);
```

**Best practice:** Dùng Keys cho testing

```dart
// In widget
TextField(
  key: Key('email_field'),
)

// In test
await tester.enterText(find.byKey(Key('email_field')), 'test@email.com');
```

#### **`find.byType()` - Tìm theo Type**

```dart
expect(find.byType(TextField), findsOneWidget);
expect(find.byType(Checkbox), findsNWidgets(3));
```

#### **`find.byIcon()` - Tìm theo Icon**

```dart
await tester.tap(find.byIcon(Icons.add));
await tester.tap(find.byIcon(Icons.delete));
```

#### **`find.byWidget()` - Tìm instance cụ thể**

```dart
final myWidget = MyWidget();
await tester.pumpWidget(myWidget);
expect(find.byWidget(myWidget), findsOneWidget);
```

#### **`find.descendant()` - Tìm widget con**

```dart
expect(
  find.descendant(
    of: find.byType(Container),
    matching: find.text('Child Text'),
  ),
  findsOneWidget,
);
```

### 7.4. Interaction APIs

#### **`tester.tap()` - Tap widget**

```dart
await tester.tap(find.byKey(Key('submit_button')));
await tester.pump();
```

#### **`tester.longPress()` - Long press**

```dart
await tester.longPress(find.text('Item'));
await tester.pumpAndSettle();
```

#### **`tester.enterText()` - Nhập text**

```dart
await tester.enterText(
  find.byKey(Key('username_field')),
  'john_doe',
);
```

**Lưu ý:** Auto clear field trước khi nhập

#### **`tester.drag()` - Drag widget**

```dart
await tester.drag(
  find.byType(Slider),
  Offset(100, 0), // dx, dy
);
await tester.pump();
```

#### **`tester.scroll()` - Scroll list**

```dart
await tester.scroll(
  find.byType(ListView),
  Offset(0, -200), // Scroll up 200 pixels
);
await tester.pump();
```

### 7.5. Matchers

#### **Widget count matchers**

```dart
// Tìm thấy đúng 1 widget
expect(find.text('Hello'), findsOneWidget);

// Không tìm thấy widget nào
expect(find.text('Goodbye'), findsNothing);

// Tìm thấy n widgets
expect(find.byType(ListTile), findsNWidgets(5));

// Tìm thấy ít nhất 1 widget
expect(find.text('Item'), findsWidgets);

// Tìm thấy ít nhất n widgets
expect(find.byType(Container), findsAtLeastNWidgets(2));
```

#### **Value matchers**

```dart
// Equality
expect(value, 42);
expect(value, equals(42));

// Comparison
expect(count, greaterThan(0));
expect(score, lessThan(100));
expect(age, greaterThanOrEqualTo(18));

// Type checking
expect(result, isA<String>());
expect(task, isA<Task>());

// Null checking
expect(value, isNull);
expect(value, isNotNull);

// Collection matchers
expect(list, isEmpty);
expect(list, isNotEmpty);
expect(list, contains('item'));
expect(list, containsAll(['a', 'b', 'c']));

// String matchers
expect(text, startsWith('Hello'));
expect(text, endsWith('World'));
expect(text, contains('middle'));
```

### 7.6. Widget access APIs

#### **`tester.widget<T>()` - Lấy widget instance**

```dart
final textField = tester.widget<TextField>(
  find.byKey(Key('email_field')),
);

expect(textField.controller?.text, 'test@email.com');
expect(textField.enabled, true);
```

#### **`tester.widgetList<T>()` - Lấy nhiều widgets**

```dart
final tiles = tester.widgetList<ListTile>(
  find.byType(ListTile),
);

expect(tiles.length, 5);
```

#### **`tester.firstWidget<T>()`**

```dart
final firstButton = tester.firstWidget<ElevatedButton>(
  find.byType(ElevatedButton),
);
```

### 7.7. Async testing

#### **`async/await` pattern**

```dart
testWidgets('async test', (tester) async {
  await tester.pumpWidget(MyApp());
  await tester.tap(find.text('Button'));
  await tester.pump();
  
  expect(find.text('Clicked'), findsOneWidget);
});
```

#### **`tester.runAsync()` - Chạy async code**

```dart
testWidgets('test with Future', (tester) async {
  await tester.pumpWidget(MyApp());
  
  await tester.runAsync(() async {
    // Call async method
    await fetchData();
  });
  
  await tester.pump();
  expect(find.text('Data loaded'), findsOneWidget);
});
```

---

## 8. BEST PRACTICES

### 8.1. Test Organization

#### **✅ DO: Group related tests**

```dart
group('Task Model', () {
  group('Toggle Functionality', () {
    test('should toggle from false to true', () { });
    test('should toggle from true to false', () { });
  });
  
  group('CopyWith Method', () {
    test('should update specified fields', () { });
    test('should keep other fields unchanged', () { });
  });
});
```

#### **✅ DO: Use descriptive test names**

```dart
// ✅ GOOD
test('should throw ArgumentError when title is empty', () { });

// ❌ BAD
test('test1', () { });
test('it works', () { });
```

### 8.2. Test Data

#### **✅ DO: Use setUp for shared data**

```dart
group('Repository Tests', () {
  late TaskRepository repository;
  late Task sampleTask;
  
  setUp(() {
    repository = TaskRepository();
    sampleTask = Task(title: 'Sample Task');
  });
  
  test('should add task', () {
    repository.addTask(sampleTask.title);
    expect(repository.taskCount, 1);
  });
});
```

#### **✅ DO: Create test-specific data**

```dart
test('should update task', () {
  final task = Task(title: 'Specific Title for This Test');
  // ...
});
```

### 8.3. Keys for Testing

#### **✅ DO: Use Keys for important widgets**

```dart
// In production code
TextField(
  key: AppKeys.emailField,
)

// In test
await tester.enterText(
  find.byKey(AppKeys.emailField),
  'test@email.com',
);
```

#### **✅ DO: Centralize keys**

```dart
// lib/core/app_keys.dart
class AppKeys {
  static const emailField = Key('email_field');
  static const passwordField = Key('password_field');
  static const loginButton = Key('login_button');
}
```

### 8.4. Assertions

#### **✅ DO: Multiple assertions in one test**

```dart
test('should create task correctly', () {
  final task = Task(title: 'Test Task');
  
  expect(task.title, 'Test Task');
  expect(task.completed, false);
  expect(task.id, isNotEmpty);
});
```

#### **❌ DON'T: Test multiple behaviors in one test**

```dart
// ❌ BAD - testing too many things
test('should add, update, and delete task', () {
  repository.addTask('Task');
  repository.updateTask(task);
  repository.deleteTask(id);
  // Too much in one test
});

// ✅ GOOD - separate tests
test('should add task', () { });
test('should update task', () { });
test('should delete task', () { });
```

### 8.5. Test Speed

#### **✅ DO: Keep unit tests fast**

```dart
// Unit tests should run in milliseconds
test('should calculate total', () {
  expect(calculateTotal([1, 2, 3]), 6);
});
```

#### **✅ DO: Minimize widget tests**

- Unit test > Widget test > Integration test
- Widget tests chậm hơn unit tests ~10x
- Integration tests chậm hơn widget tests ~2x

---

## 9. TÓM TẮT

### Test Coverage trong Lab 11

| Loại Test | Số lượng | Files | Thời gian |
|-----------|----------|-------|-----------|
| Unit Tests | ~13 tests | 2 files | ~2-3s |
| Widget Tests | ~7 tests | 1 file | ~5s |
| Navigation Tests | ~3 tests | 1 file | ~6s |
| Integration Tests | ~4 tests | 1 file | ~8s |
| **TỔNG** | **~27 tests** | **4 test files** | **~12s** |

### Test Pyramid Distribution

```
Unit Tests:     48%  (13/27)
Widget Tests:   26%  (7/27)
Navigation:     11%  (3/27)
Integration:    15%  (4/27)
```

→ Gần với ideal pyramid (70-20-10)

### Key Takeaways

1. **Unit Tests là nền tảng** - nhiều nhất, chạy nhanh nhất
2. **Widget Tests cover UI** - test interactions mà không cần device
3. **Navigation Tests quan trọng** - screens phải kết nối đúng
4. **Integration Tests cho user flows** - test end-to-end scenarios
5. **AAA Pattern** - tất cả tests đều có cấu trúc rõ ràng
6. **Keys for testing** - dùng Keys để tìm widgets dễ dàng
7. **Helper files** - tránh code lặp với test_app.dart

---

## PHỤ LỤC: COMMANDS REFERENCE

### Chạy Tests

```bash
# Tất cả tests
flutter test

# 1 file cụ thể
flutter test test/unit/task_model_test.dart

# 1 folder
flutter test test/unit/

# Theo tên
flutter test --name "toggle"

# Verbose
flutter test --verbose

# Coverage
flutter test --coverage

# Watch mode
flutter test --watch
```

### Analyze Code

```bash
# Static analysis
flutter analyze

# Format code
flutter format .
```

---

**Tài liệu này giải thích chi tiết 100% các test files trong Lab 11. Mọi test case, API, và pattern đều được document đầy đủ.** 🎯

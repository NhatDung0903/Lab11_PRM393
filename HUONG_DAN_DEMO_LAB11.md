# HƯỚNG DẪN DEMO LAB 11
# TESTING & DEBUGGING IN FLUTTER – TASKLY APP

---

## MỤC LỤC

1. [GIỚI THIỆU DEMO](#phần-1--giới-thiệu-demo)
2. [CHUẨN BỊ TRƯỚC KHI DEMO](#phần-2--chuẩn-bị-trước-khi-demo)
3. [THỨ TỰ DEMO TRONG BÀI THUYẾT TRÌNH](#phần-3--thứ-tự-demo-trong-bài-thuyết-trình)
4. [CÁCH GIẢI THÍCH KHI DEMO](#phần-4--cách-giải-thích-khi-demo)
5. [NHỮNG ĐIỂM QUAN TRỌNG CẦN NHẤN MẠNH](#phần-5--những-điểm-quan-trọng-cần-nhấn-mạnh)
6. [CHECKLIST TRƯỚC KHI DEMO](#phần-6--checklist-trước-khi-demo)

---

## PHẦN 1 – GIỚI THIỆU DEMO

### Mục tiêu của Demo

Demo này nhằm minh họa đầy đủ các kỹ thuật **Testing & Debugging trong Flutter** qua ứng dụng Taskly App – một ứng dụng quản lý công việc đơn giản nhưng có đủ các tầng kiến trúc để thực hành testing hiệu quả.

### Liên kết với Nội dung Bài Thuyết Trình

Demo sẽ kết nối trực tiếp với các khái niệm lý thuyết trong Module 11:

- **Tầm quan trọng của Performance và Debugging** → Demo DevTools để phân tích hiệu năng
- **Flutter Testing Pyramid** → Demo 3 loại test: Unit, Widget, Integration
- **AAA Pattern** → Từng test case đều tuân theo Arrange-Act-Assert
- **Unit Testing** → Test logic nghiệp vụ của Task model
- **Widget Testing** → Test UI components và tương tác người dùng
- **Navigation Testing** → Test điều hướng giữa các màn hình
- **Integration Testing** → Test toàn bộ luồng người dùng
- **Flutter DevTools** → Demo Widget Inspector và Performance tools
- **Best Practices** → Giải thích cách tổ chức test và tại sao cần testing

### Taskly App là gì?

Taskly App là ứng dụng quản lý công việc (Task Management) được thiết kế với kiến trúc phân tầng rõ ràng:

```
UI Layer (Screens & Widgets)
    ↓
State Layer (Provider - TaskProvider)
    ↓
Data Layer (Repository - TaskRepository)
    ↓
Model Layer (Task Model)
```

**Tính năng chính:**
- Thêm task mới
- Đánh dấu task hoàn thành (checkbox)
- Xóa task
- Xem chi tiết task
- Chỉnh sửa thông tin task

---

## PHẦN 2 – CHUẨN BỊ TRƯỚC KHI DEMO

### Bước 1: Mở Project trong VS Code

1. Mở VS Code
2. Chọn **File → Open Folder**
3. Chọn thư mục `lab11`
4. Đợi VS Code load project (extensions sẽ tự động kích hoạt)

### Bước 2: Cài đặt Dependencies

Chạy lệnh sau trong Terminal để tải các package cần thiết:

```bash
flutter pub get
```

**Giải thích:** Lệnh này sẽ tải tất cả các dependencies được khai báo trong `pubspec.yaml`, bao gồm:
- `provider`: Quản lý state
- `uuid`: Tạo ID duy nhất cho task
- `flutter_test`: Framework để viết test

### Bước 3: Kiểm tra Test Suite

Chạy tất cả các test để đảm bảo project hoạt động tốt:

```bash
flutter test
```

**Kết quả mong đợi:**
- Tất cả test cases phải PASS (màu xanh)
- Không có test nào FAIL
- Hiển thị tổng số test đã chạy (ví dụ: "All tests passed!")

**Nếu có lỗi:**
- Kiểm tra lại dependencies đã cài đặt chưa
- Đảm bảo Flutter SDK đã được cấu hình đúng
- Xem log lỗi để xác định vấn đề

### Bước 4: Chạy Ứng dụng

Đảm bảo đã kết nối thiết bị hoặc mở emulator, sau đó chạy:

```bash
flutter run
```

**Ứng dụng sẽ hiển thị:**

1. **Màn hình ban đầu:**
   - Tiêu đề "Task List" trên AppBar
   - Input field với hint text "Add a new task..."
   - Button "Add" màu xanh dương
   - Thông báo "No tasks yet. Add one!" ở giữa màn hình

2. **Khi thêm task:**
   - Danh sách task xuất hiện thay cho empty state
   - Mỗi task có checkbox bên trái, tiêu đề ở giữa, icon delete bên phải

3. **Khi tap vào task:**
   - Chuyển sang màn hình Task Detail
   - Hiển thị form để chỉnh sửa title, description
   - Button "Save Changes" ở dưới cùng

### Bước 5: Chuẩn bị các File Demo

Mở sẵn các file sau trong VS Code để demo:

**Tab 1:** `lib/main.dart` – Entry point  
**Tab 2:** `lib/models/task.dart` – Model layer  
**Tab 3:** `test/unit/task_model_test.dart` – Unit test  
**Tab 4:** `test/widget/task_list_widget_test.dart` – Widget test  
**Tab 5:** `test/widget/task_navigation_test.dart` – Navigation test  
**Tab 6:** `test/widget/task_integration_test.dart` – Integration test

---

## PHẦN 3 – THỨ TỰ DEMO TRONG BÀI THUYẾT TRÌNH

---

## BƯỚC 1 – Giới thiệu Kiến trúc Project

### Nội dung Demo

Mở file `lib/main.dart` và giải thích comment header:

```dart
/// Architecture:
/// UI Layer -> State Layer (Provider) -> Data Layer (Repository) -> Model Layer
```

### Script Demo

> "Trước khi đi vào testing, chúng ta cần hiểu kiến trúc của Taskly App. Ứng dụng được thiết kế theo mô hình phân tầng rõ ràng."

**Giải thích từng layer:**

1. **Model Layer (`lib/models/task.dart`)**
   - Chứa business logic
   - Model `Task` có các thuộc tính: id, title, description, dueDate, completed
   - Phương thức `toggle()` để chuyển đổi trạng thái completed

2. **Data Layer (`lib/repository/task_repository.dart`)**
   - Quản lý CRUD operations
   - Lưu trữ tasks trong memory (List)
   - Các phương thức: getAllTasks(), addTask(), updateTask(), deleteTask()

3. **State Layer (`lib/providers/task_provider.dart`)**
   - Sử dụng ChangeNotifier (Provider pattern)
   - Kết nối giữa UI và Repository
   - Khi có thay đổi, gọi `notifyListeners()` để update UI

4. **UI Layer (`lib/screens/`)**
   - TaskListScreen: Màn hình danh sách
   - TaskDetailScreen: Màn hình chi tiết
   - Các widgets: TaskTile, TaskInputBar, EmptyTaskState

### Tại sao Kiến trúc này Giúp Testing?

> "Kiến trúc phân tầng giúp chúng ta test từng phần độc lập:"

- **Model Layer** → Unit Test (không cần UI, không cần database)
- **Data Layer** → Unit Test (mock data dễ dàng)
- **UI Layer** → Widget Test (test riêng UI components)
- **Toàn bộ App** → Integration Test (test luồng người dùng)

**Kết nối với Flutter Testing Pyramid:**

```
       /\
      /  \      → Integration Tests (ít nhất, test luồng quan trọng)
     /____\
    /      \    → Widget Tests (nhiều hơn, test UI components)
   /________\
  /          \  → Unit Tests (nhiều nhất, test logic nhanh)
 /____________\
```

---

## BƯỚC 2 – Demo Unit Test

### Mở File

```
test/unit/task_model_test.dart
```

### Nội dung Demo

**1. Giải thích Unit Testing:**

> "Unit Testing là việc kiểm tra từng đơn vị nhỏ nhất của code – thường là một function hoặc method – một cách độc lập, không phụ thuộc vào UI hay database."

**2. Show 1 test case cụ thể:**

```dart
test('should toggle completed from false to true', () {
  // Arrange
  final task = Task(title: 'Test Task', completed: false);
  
  // Act
  final toggledTask = task.toggle();
  
  // Assert
  expect(task.completed, false); // Original unchanged
  expect(toggledTask.completed, true); // Toggled to true
});
```

**3. Giải thích AAA Pattern:**

> "Mỗi test case đều tuân theo AAA pattern:"

- **Arrange** (Chuẩn bị): Tạo đối tượng cần test với data ban đầu
- **Act** (Hành động): Gọi method cần test (ở đây là `toggle()`)
- **Assert** (Kiểm tra): Verify kết quả có đúng như mong đợi không

**4. Giải thích `expect()`:**

- `expect(actual, matcher)`: So sánh giá trị thực tế với giá trị mong đợi
- `expect(task.completed, false)`: Kiểm tra task ban đầu vẫn là false (immutability)
- `expect(toggledTask.completed, true)`: Kiểm tra task mới đã chuyển thành true

### Chạy Test

```bash
flutter test test/unit/task_model_test.dart
```

**Kết quả hiển thị:**

```
00:02 +4: All tests passed!
```

### Script Demo

> "Bây giờ chúng ta chạy Unit Test. Như các bạn thấy, tất cả 4 test cases đều PASS trong vòng 2 giây. Unit test rất nhanh vì không cần render UI hay khởi động emulator."

**Các test cases trong file:**

1. ✅ should have default completed value as false
2. ✅ should toggle completed from false to true
3. ✅ should toggle completed from true to false
4. ✅ should toggle twice and return to original state

### Kết nối với Lý thuyết

> "Unit Test chiếm phần lớn trong Testing Pyramid vì:"
> - Chạy rất nhanh (milliseconds)
> - Dễ viết, dễ maintain
> - Phát hiện lỗi sớm ngay ở tầng logic
> - Không tốn tài nguyên (không cần UI, device)

---

## BƯỚC 3 – Demo Widget Test

### Mở File

```
test/widget/task_list_widget_test.dart
```

### Nội dung Demo

**1. Giải thích Widget Testing:**

> "Widget Testing cho phép chúng ta kiểm tra UI components và tương tác người dùng mà không cần chạy app trên thiết bị thật. Flutter tạo một môi trường ảo để render widgets."

**2. Show test case 'should add task':**

```dart
testWidgets('should add task when user enters text and taps add', 
    (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  
  // Act
  await tester.enterText(
    find.byKey(AppKeys.taskTextField),
    'My First Task',
  );
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Assert
  expect(find.text('My First Task'), findsOneWidget);
});
```

**3. Giải thích các API quan trọng:**

#### `pumpWidget()` / `pumpTestApp()`
- Render widget trong môi trường test
- `pumpTestApp()` là helper function wrap widget với Provider

#### `tester.enterText()`
- Mô phỏng việc người dùng nhập text vào TextField
- Tham số 1: Tìm TextField theo Key
- Tham số 2: Nội dung text cần nhập

#### `tester.tap()`
- Mô phỏng việc người dùng tap vào widget
- Tìm widget theo Key hoặc Text

#### `tester.pump()`
- Rebuild widget sau khi có thay đổi state
- Tương tự `setState()` trong code thật

#### `find.text()`, `find.byKey()`
- Tìm widget trong widget tree
- `find.text('My First Task')`: Tìm widget hiển thị text này
- `find.byKey(AppKeys.taskTextField)`: Tìm widget có Key cụ thể

#### `expect()` với matchers
- `findsOneWidget`: Tìm thấy đúng 1 widget
- `findsNothing`: Không tìm thấy widget nào
- `findsNWidgets(n)`: Tìm thấy n widgets

### Chạy Test

```bash
flutter test test/widget/task_list_widget_test.dart
```

**Kết quả:**

```
00:05 +5: All tests passed!
```

### Script Demo

> "Widget Test mất nhiều thời gian hơn Unit Test một chút (5 giây) vì cần render UI, nhưng vẫn nhanh hơn nhiều so với chạy app thật. Flutter tạo một 'virtual screen' để test UI components."

**Các test cases:**

1. ✅ should display empty state when no tasks
2. ✅ should add task when user enters text and taps add
3. ✅ should display multiple tasks
4. ✅ should toggle task completion when checkbox tapped
5. ✅ should delete task when delete button tapped

### Kết nối với Lý thuyết

> "Widget Testing rất quan trọng vì:"
> - Phần lớn bug xuất hiện ở UI layer
> - Có thể test tương tác người dùng (tap, scroll, input)
> - Nhanh hơn manual testing trên device
> - Tự động hóa regression testing

---

## BƯỚC 4 – Demo Navigation Test

### Mở File

```
test/widget/task_navigation_test.dart
```

### Nội dung Demo

**1. Giải thích Navigation Testing:**

> "Navigation Testing là một dạng đặc biệt của Widget Test, tập trung vào việc kiểm tra điều hướng giữa các màn hình."

**2. Show test case:**

```dart
testWidgets('should navigate to Task Detail when task is tapped', 
    (tester) async {
  // Arrange
  final seedTask = Task(
    id: 'test-task-1',
    title: 'Test Task for Navigation',
  );
  await pumpSeededTestApp(tester, const TaskListScreen(), [seedTask]);
  
  // Act
  await tester.tap(find.byKey(AppKeys.taskTile(seedTask.id)));
  await tester.pumpAndSettle();
  
  // Assert
  expect(find.text('Task Detail'), findsOneWidget);
  expect(find.byKey(AppKeys.detailTitleField), findsOneWidget);
});
```

**3. Giải thích các điểm đặc biệt:**

#### `pumpSeededTestApp()`
- Helper function để khởi tạo app với data có sẵn
- Không cần add task qua UI, tiết kiệm thời gian test

#### `pumpAndSettle()`
- Chờ tất cả animation hoàn thành
- Khác với `pump()`: chỉ rebuild 1 frame
- `pumpAndSettle()`: rebuild cho đến khi không còn animation

#### Verify màn hình mới
- Kiểm tra AppBar title: "Task Detail"
- Kiểm tra các widget đặc trưng của màn hình Detail
- Verify data được truyền đúng

### Chạy Test

```bash
flutter test test/widget/task_navigation_test.dart
```

### Script Demo

> "Navigation Test đảm bảo người dùng có thể di chuyển giữa các màn hình đúng cách. Test này mô phỏng việc tap vào task, chờ animation điều hướng hoàn thành, rồi verify màn hình Detail đã hiển thị."

**Các test cases:**

1. ✅ should navigate to Task Detail when task is tapped
2. ✅ should navigate back to Task List when back button pressed
3. ✅ should pass task data to Detail screen correctly

### Kết nối với Lý thuyết

> "Navigation là một điểm dễ phát sinh bug:"
> - Truyền data sai giữa các màn hình
> - Memory leak khi không dispose controller
> - Animation bị gián đoạn
> - Navigation Testing giúp phát hiện sớm các vấn đề này

---

## BƯỚC 5 – Demo Integration Test

### Mở File

```
test/widget/task_integration_test.dart
```

### Nội dung Demo

**1. Giải thích Integration Testing:**

> "Integration Test kiểm tra toàn bộ luồng người dùng từ đầu đến cuối, đảm bảo tất cả các phần của app hoạt động đúng khi kết hợp với nhau."

**2. Show test case 'full task lifecycle':**

```dart
testWidgets('should complete full task lifecycle: add, edit, save, verify',
    (tester) async {
  // Arrange
  await pumpTestApp(tester, const TaskListScreen());
  
  // Act: Step 1 - Add a new task
  await tester.enterText(find.byKey(AppKeys.taskTextField), 'Original Title');
  await tester.tap(find.byKey(AppKeys.addTaskButton));
  await tester.pump();
  
  // Act: Step 2 - Navigate to detail
  await tester.tap(find.text('Original Title'));
  await tester.pumpAndSettle();
  
  // Act: Step 3 - Edit title
  await tester.enterText(find.byKey(AppKeys.detailTitleField), 'Updated Title');
  
  // Act: Step 4 - Save
  await tester.tap(find.byKey(AppKeys.detailSaveButton));
  await tester.pumpAndSettle();
  
  // Assert
  expect(find.text('Updated Title'), findsOneWidget);
  expect(find.text('Original Title'), findsNothing);
});
```

**3. Giải thích luồng người dùng:**

> "Test này mô phỏng một user journey hoàn chỉnh:"

**Bước 1: Add Task**
- Người dùng nhập "Original Title"
- Tap button Add
- Task xuất hiện trong danh sách

**Bước 2: Open Detail**
- Tap vào task vừa tạo
- Điều hướng sang màn hình Detail
- Verify data hiển thị đúng

**Bước 3: Edit Title**
- Sửa title thành "Updated Title"
- Modify text trong TextField

**Bước 4: Save**
- Tap button Save
- Điều hướng về màn hình List

**Bước 5: Verify**
- Kiểm tra title đã được update
- "Original Title" không còn tồn tại
- "Updated Title" hiển thị trong list

### Chạy Test

```bash
flutter test test/widget/task_integration_test.dart
```

### Script Demo

> "Integration Test là đỉnh của Testing Pyramid. Chúng ta viết ít test cases hơn nhưng mỗi test case cover một luồng quan trọng của app. Test này đảm bảo rằng add task, navigation, edit, và save đều hoạt động trơn tru khi kết hợp với nhau."

**Các test cases:**

1. ✅ should complete full task lifecycle: add, edit, save, verify
2. ✅ should persist task state when navigating back and forth
3. ✅ should handle multiple tasks in complete workflow

### Kết nối với Lý thuyết

> "Integration Test có đặc điểm:"
> - Chạy chậm hơn Unit và Widget Test
> - Cover nhiều components cùng lúc
> - Phát hiện lỗi integration (khi các phần kết hợp không tương thích)
> - Chỉ nên viết cho các user flows quan trọng, ảnh hưởng trực tiếp đến business

---

## BƯỚC 6 – Demo Chạy Ứng dụng Thật

### Chạy App

```bash
flutter run
```

### Thao tác Demo

> "Bây giờ chúng ta chạy app thật để thấy những gì vừa test."

**Bước 1: Thêm task**
- Nhập "Học Flutter Testing"
- Tap button Add
- Task xuất hiện trong danh sách

👉 *"Đây chính là những gì chúng ta đã test trong Widget Test: enterText và tap button."*

**Bước 2: Tick checkbox**
- Tap vào checkbox của task
- Task được gạch ngang, màu xám
- Icon checklist thay đổi

👉 *"Widget Test đã verify hành vi này trong test case 'should toggle task completion'."*

**Bước 3: Xóa task**
- Tap icon delete (trash)
- Task biến mất khỏi danh sách

👉 *"Widget Test cũng cover trường hợp này trong test case 'should delete task'."*

**Bước 4: Mở task detail**
- Thêm task mới "Thuyết trình Lab 11"
- Tap vào task
- Màn hình Detail hiển thị

👉 *"Navigation Test đã kiểm tra điều hướng này."*

**Bước 5: Sửa title**
- Sửa title thành "Thuyết trình Lab 11 - Testing & Debugging"
- Thêm description: "Chuẩn bị kỹ slide và demo"

**Bước 6: Save**
- Tap button "Save Changes"
- Quay về màn hình List
- Title đã được cập nhật

👉 *"Integration Test đã kiểm tra toàn bộ luồng này từ đầu đến cuối."*

### Kết nối với Tests

> "Như các bạn thấy, mọi thứ chúng ta test đều hoạt động chính xác trên app thật. Đây là lợi ích của testing: chúng ta có confidence rằng code mới không làm hỏng features cũ."

---

## BƯỚC 7 – Demo DevTools

### Mở Flutter DevTools

**Cách 1: Từ Terminal**

Sau khi chạy `flutter run`, trong output sẽ có dòng:

```
An Observatory debugger and profiler on Chrome is available at:
http://127.0.0.1:xxxxx/
```

Nhấn `Ctrl+Click` vào link, DevTools sẽ tự động mở.

**Cách 2: Từ VS Code**

1. Chạy app (F5 hoặc Ctrl+F5)
2. Mở Command Palette (Ctrl+Shift+P)
3. Gõ: "Dart: Open DevTools"
4. Chọn session đang chạy

### Demo 1: Widget Inspector

> "Widget Inspector cho phép chúng ta khám phá widget tree và debug layout issues."

**Các tính năng demo:**

#### 1. Widget Tree
- Click vào task trong app → Widget Inspector highlight task tile
- Show widget hierarchy:
  ```
  TaskTile
  ├─ ListTile
  │  ├─ Checkbox (leading)
  │  ├─ Text (title)
  │  └─ IconButton (trailing)
  ```

👉 *"Đây giúp chúng ta hiểu cấu trúc UI và debug khi layout không đúng."*

#### 2. Layout Explorer
- Select một widget
- Show layout constraints:
  - Width constraints: min/max
  - Height constraints: min/max
  - Padding, margin values
  
👉 *"Khi gặp overflow error (yellow-black stripes), ta dùng tool này để xem constraints."*

#### 3. Select Widget Mode
- Click icon "Select Widget Mode"
- Click vào app, Widget Inspector auto focus widget đó
- Show properties: size, position, constraints

👉 *"Rất hữu ích khi debug: 'Tại sao widget này không hiển thị?' → Check size = 0, constraint bị giới hạn."*

### Demo 2: Performance Tools

> "Performance tools giúp phát hiện vấn đề về hiệu năng: rebuild không cần thiết, animation lag, memory leak."

**Các tính năng demo:**

#### 1. Performance Overlay
Trong DevTools, chọn tab **Performance**

- **Frame Rendering Chart**: Show FPS (60fps là mục tiêu)
- **GPU Thread**: Rendering time
- **UI Thread**: Dart code execution time

**Demo thực tế:**

- Scroll danh sách task nhanh
- Check FPS có giảm xuống dưới 60 không
- Nếu có, bars sẽ màu đỏ → Performance issue

👉 *"Trong production app, nếu scroll lag, ta dùng tool này để tìm widget nào rebuild quá nhiều."*

#### 2. Widget Rebuild Stats

- Bật "Track Widget Rebuilds"
- Thao tác trên app (add task, toggle, delete)
- DevTools hiển thị widget nào rebuild bao nhiêu lần

**Ví dụ problem:**

```
TaskListView: rebuilt 50 times
└─ TaskTile #1: rebuilt 50 times  ← Problem!
   TaskTile #2: rebuilt 50 times
   TaskTile #3: rebuilt 50 times
```

👉 *"Nếu thêm 1 task mà tất cả tiles đều rebuild → Không tối ưu! Nên dùng const widgets hoặc keys để tránh rebuild không cần thiết."*

#### 3. Memory Tab

- Show memory usage theo thời gian
- Phát hiện memory leak: memory tăng liên tục không giảm

**Demo:**

- Mở/đóng Task Detail nhiều lần
- Check memory có tăng liên tục không
- Nếu có → Memory leak (controller không dispose)

👉 *"Trong Taskly App, chúng ta đã dispose TextEditingController đúng cách nên không có leak."*

### Kết nối với Lý thuyết

> "Flutter DevTools là công cụ debugging mạnh mẽ. Khi test phát hiện bug, DevTools giúp ta tìm root cause. Khi app chạy chậm, DevTools chỉ ra performance bottleneck."

**Best Practices:**

- Luôn check Performance tab khi app có nhiều animation
- Dùng Widget Inspector khi gặp layout issue
- Monitor Memory khi app chạy lâu (để phát hiện leak)

---

## PHẦN 4 – CÁCH GIẢI THÍCH KHI DEMO

### Câu Mở đầu cho từng Phần

#### Khi Demo Unit Test:

> "Bây giờ chúng ta sẽ xem Unit Testing hoạt động như thế nào. Unit Test kiểm tra logic nghiệp vụ mà không cần giao diện người dùng. Điều này giúp chúng ta phát hiện lỗi sớm nhất, ngay ở tầng Model."

#### Khi Demo Widget Test:

> "Tiếp theo là Widget Testing. Widget Test cho phép chúng ta mô phỏng thao tác người dùng trên UI – như nhập text, tap button, scroll – mà không cần chạy app trên thiết bị thật. Flutter tạo một môi trường ảo để render và test widgets."

#### Khi Demo Navigation Test:

> "Navigation Testing là một phần quan trọng của Widget Test. Chúng ta cần đảm bảo người dùng có thể di chuyển giữa các màn hình một cách mượt mà, và data được truyền đúng giữa các màn hình."

#### Khi Demo Integration Test:

> "Integration Test kiểm tra toàn bộ luồng người dùng từ đầu đến cuối. Thay vì test từng phần riêng lẻ, chúng ta test xem tất cả các phần có hoạt động tốt khi kết hợp với nhau không."

#### Khi Demo App Thật:

> "Sau khi đã viết và chạy tests, bây giờ chúng ta sẽ chạy ứng dụng thật để thấy những gì đã test. Các bạn sẽ thấy mọi thao tác chúng ta test đều hoạt động chính xác trên app."

#### Khi Demo DevTools:

> "Flutter DevTools là công cụ debugging mạnh mẽ giúp chúng ta phân tích hiệu năng, kiểm tra widget tree, và tìm ra các vấn đề về layout hay memory. Đây là công cụ không thể thiếu khi develop app Flutter."

### Câu Giải thích Kỹ thuật

#### Giải thích AAA Pattern:

> "Mọi test case đều tuân theo AAA pattern: **Arrange** – chuẩn bị data; **Act** – thực hiện hành động cần test; **Assert** – kiểm tra kết quả có đúng không. Pattern này giúp test dễ đọc và maintain."

#### Giải thích `expect()`:

> "`expect()` là hàm để verify kết quả. Nếu kết quả thực tế khác với mong đợi, test sẽ fail và báo lỗi. Ví dụ: `expect(task.completed, false)` – chúng ta expect task.completed phải là false."

#### Giải thích `pump()`:

> "Trong Flutter, khi state thay đổi, UI cần rebuild. `pump()` giống như `setState()` – nó trigger rebuild để UI cập nhật. Nếu không gọi `pump()`, UI sẽ không thay đổi và test sẽ fail."

#### Giải thích `pumpAndSettle()`:

> "`pumpAndSettle()` khác với `pump()` ở chỗ nó sẽ đợi tất cả animation hoàn thành. Khi có navigation, Flutter có animation chuyển màn hình. Chúng ta cần `pumpAndSettle()` để đợi animation xong rồi mới verify màn hình mới."

#### Giải thích Testing Pyramid:

> "Testing Pyramid cho chúng ta biết nên viết bao nhiêu test của mỗi loại. Unit Test ở dưới cùng, nhiều nhất, vì chạy nhanh và dễ viết. Widget Test ở giữa, ít hơn. Integration Test ở đỉnh, ít nhất, vì chạy chậm và khó maintain."

### Câu Kết nối giữa Test và App Thật

> "Như các bạn vừa thấy trong Integration Test, chúng ta test luồng add → edit → save. Và bây giờ khi chạy app thật, luồng này hoạt động chính xác như đã test. Đây là lợi ích của testing: confidence!"

### Câu Nhấn mạnh Best Practices

> "Một best practice quan trọng là: Unit Test phải chiếm số lượng nhiều nhất. Tại sao? Vì phần lớn lỗi UI bắt nguồn từ lỗi logic. Nếu logic đúng, UI thường sẽ đúng. Và Unit Test rất nhanh, chạy cả trăm tests trong vài giây."

> "Integration Test chỉ nên viết cho các luồng quan trọng, ảnh hưởng trực tiếp đến business – như checkout trong e-commerce, hoặc send message trong chat app. Không nên viết Integration Test cho mọi tính năng vì rất tốn thời gian."

> "DevTools không chỉ dùng khi có bug. Chúng ta nên dùng nó thường xuyên trong quá trình develop để phát hiện performance issues sớm. Một app chạy trơn tru (60fps) sẽ cho user experience tốt hơn rất nhiều."

---

## PHẦN 5 – NHỮNG ĐIỂM QUAN TRỌNG CẦN NHẤN MẠNH

### 1. Phần lớn Lỗi UI bắt nguồn từ Lỗi Logic

**Giải thích:**

Nhiều developer nghĩ lỗi UI là do code UI sai. Nhưng thực tế, UI chỉ hiển thị data. Nếu data sai (do lỗi logic ở tầng Model hoặc Repository), UI sẽ hiển thị sai.

**Ví dụ:**

- Bug: "Checkbox không toggle được"
- Root cause: Method `toggle()` trong Task model có lỗi → trả về sai giá trị
- Fix: Sửa logic trong Task model, không cần sửa UI

**Kết luận:**

→ Viết Unit Test kỹ cho tầng logic → phát hiện lỗi sớm → ít bug ở UI layer

### 2. Unit Test nên chiếm Số lượng Nhiều nhất

**Lý do:**

1. **Chạy nhanh**: 100 unit tests chạy trong < 5 giây
2. **Dễ viết**: Không cần setup UI, không cần mock nhiều thứ
3. **Dễ maintain**: Code thay đổi → chỉ cần update ít tests
4. **Phát hiện lỗi sớm**: Ngay ở tầng logic, trước khi lỗi lan sang UI

**Con số lý tưởng (theo Testing Pyramid):**

- Unit Tests: 70%
- Widget Tests: 20%
- Integration Tests: 10%

**Trong Taskly App:**

- Unit Tests: 6 test files (task_model, task_repository, task_provider)
- Widget Tests: 3 test files (task_list, task_navigation, task_detail)
- Integration Tests: 2 test files (full flows)

### 3. Integration Test chỉ dùng cho Luồng Quan trọng

**Nguyên tắc:**

Integration Test không phải là thay thế cho manual testing. Chúng ta chỉ viết Integration Test cho:

- **Critical user flows**: Luồng ảnh hưởng trực tiếp đến business
- **Happy paths**: Luồng chính người dùng thường xuyên thực hiện
- **High-risk features**: Tính năng dễ bị lỗi khi có thay đổi

**Ví dụ trong Taskly App:**

✅ **Nên viết Integration Test:**
- Add task → Edit → Save → Verify (luồng chính)
- Add multiple tasks → Toggle → Delete (luồng thường dùng)

❌ **Không cần Integration Test:**
- Edge cases: Nhập task với 10,000 ký tự
- Error handling: Network timeout (dùng Unit Test là đủ)
- UI edge cases: Scroll to bottom (dùng Widget Test)

### 4. DevTools giúp phát hiện vấn đề Layout và Performance

**Vấn đề Layout:**

- **Overflow errors**: Yellow-black stripes
  → Dùng Widget Inspector để check constraints
  
- **Widget không hiển thị**: Size = 0
  → Dùng Select Widget Mode để inspect

- **Layout không đúng thiết kế**: Padding, margin sai
  → Widget Inspector show exact values

**Vấn đề Performance:**

- **Scroll lag**: FPS < 60
  → Performance tab show GPU/UI thread time
  
- **Rebuild quá nhiều**: App chậm khi thao tác
  → Track Widget Rebuilds để tìm widget rebuild không cần thiết
  
- **Memory leak**: Memory tăng liên tục
  → Memory tab show memory usage chart

**Best Practices:**

- Check DevTools ngay khi build feature mới (không đợi đến khi có bug)
- Monitor Performance tab khi có animation hoặc scroll
- Dùng Widget Inspector thay vì `print()` để debug layout

### 5. Kiến trúc Phân tầng giúp Testing Dễ dàng

**Tại sao phân tầng?**

Nếu tất cả code viết trong 1 file:
- Không thể test riêng logic
- Không thể mock data
- Khó maintain

Với kiến trúc phân tầng:
- **Model Layer**: Test logic thuần túy (Unit Test)
- **Repository Layer**: Test CRUD operations (Unit Test với mock)
- **Provider Layer**: Test state management (Unit Test)
- **UI Layer**: Test components và interaction (Widget Test)
- **Full App**: Test user flows (Integration Test)

**Ví dụ:**

```dart
// ❌ BAD: Tất cả logic trong UI
class TaskListScreen extends StatelessWidget {
  List<Task> tasks = [];
  
  void addTask(String title) {
    tasks.add(Task(id: Uuid().v4(), title: title));  // Logic lẫn lộn với UI
  }
}
// → Không thể test logic addTask() mà không render UI

// ✅ GOOD: Tách logic ra Repository
class TaskRepository {
  List<Task> tasks = [];
  
  void addTask(Task task) {
    tasks.add(task);
  }
}
// → Có thể test addTask() đơn giản với Unit Test
```

### 6. Test không phải là mất Thời gian

**Mindset sai:**

> "Viết test tốn thời gian, không kịp deadline."

**Thực tế:**

- **Không có test**: Fix 1 bug → sinh ra 2 bugs mới → manual test lại toàn bộ app → tốn rất nhiều thời gian
- **Có test**: Fix 1 bug → run tests (30 giây) → đảm bảo không làm hỏng features cũ → tiết kiệm thời gian

**Thời gian thực tế:**

- Viết 1 Unit Test: 2-5 phút
- Viết 1 Widget Test: 5-10 phút
- Viết 1 Integration Test: 10-15 phút

Nhưng:

- Manual test 1 feature: 5-10 phút
- Manual test toàn bộ app: 30-60 phút
- Tìm bug regression: 1-2 giờ

**Kết luận:**

→ Đầu tư 1 giờ viết test = tiết kiệm 10 giờ debug và manual test sau này

---

## PHẦN 6 – CHECKLIST TRƯỚC KHI DEMO

### ✅ Checklist Kỹ thuật

- [ ] **Project build thành công**
  ```bash
  flutter build apk --debug
  ```
  Không có lỗi compile.

- [ ] **Tất cả tests pass**
  ```bash
  flutter test
  ```
  Kết quả: "All tests passed!"

- [ ] **Ứng dụng chạy bình thường**
  ```bash
  flutter run
  ```
  App mở được, không crash khi thao tác.

- [ ] **DevTools mở được**
  Sau khi chạy app, DevTools link xuất hiện trong terminal.

- [ ] **Đã test các tính năng chính**
  - Add task ✓
  - Toggle checkbox ✓
  - Delete task ✓
  - Navigate to Detail ✓
  - Edit và Save ✓

### ✅ Checklist Chuẩn bị File

- [ ] **Các file demo đã mở trong VS Code:**
  - Tab 1: `lib/main.dart`
  - Tab 2: `lib/models/task.dart`
  - Tab 3: `test/unit/task_model_test.dart`
  - Tab 4: `test/widget/task_list_widget_test.dart`
  - Tab 5: `test/widget/task_navigation_test.dart`
  - Tab 6: `test/widget/task_integration_test.dart`

- [ ] **Terminal đã mở và sẵn sàng:**
  - Terminal 1: Để chạy tests
  - Terminal 2: Để chạy app (`flutter run`)

- [ ] **DevTools đã test trước:**
  - Biết cách mở DevTools từ terminal
  - Widget Inspector hoạt động
  - Performance tab hiển thị đúng

### ✅ Checklist Nội dung Demo

- [ ] **Hiểu rõ kiến trúc project:**
  - Model → Repository → Provider → UI
  - Giải thích được tại sao phân tầng giúp testing

- [ ] **Hiểu AAA Pattern:**
  - Arrange - Act - Assert
  - Giải thích được từng phần

- [ ] **Hiểu các API test:**
  - `pumpWidget()`, `pump()`, `pumpAndSettle()`
  - `enterText()`, `tap()`, `drag()`
  - `find.byKey()`, `find.text()`, `find.byType()`
  - `expect()` với matchers: `findsOneWidget`, `findsNothing`

- [ ] **Hiểu Testing Pyramid:**
  - Unit Test: 70% (nhiều nhất)
  - Widget Test: 20%
  - Integration Test: 10% (ít nhất)

- [ ] **Hiểu DevTools:**
  - Widget Inspector: inspect widget tree và layout
  - Performance: monitor FPS và rebuild
  - Memory: phát hiện memory leak

### ✅ Checklist Slide Thuyết trình

Đảm bảo slide có các phần tương ứng với demo:

- [ ] Slide giới thiệu Flutter Testing Pyramid → Demo giải thích pyramid
- [ ] Slide AAA Pattern → Demo Unit Test với AAA
- [ ] Slide Unit Testing → Demo `task_model_test.dart`
- [ ] Slide Widget Testing → Demo `task_list_widget_test.dart`
- [ ] Slide Navigation Testing → Demo `task_navigation_test.dart`
- [ ] Slide Integration Testing → Demo `task_integration_test.dart`
- [ ] Slide DevTools → Demo Widget Inspector và Performance
- [ ] Slide Best Practices → Nhấn mạnh các điểm quan trọng

### ✅ Checklist Trước khi Lên sân khấu

- [ ] Laptop đã sạc đầy pin
- [ ] Đã kết nối máy chiếu / HDMI và test hiển thị
- [ ] VS Code đã mở project, các tabs đã chuẩn bị
- [ ] Terminal đã ở thư mục project (`cd lab11`)
- [ ] Emulator đã mở sẵn (hoặc device đã kết nối)
- [ ] Internet ổn định (nếu cần download packages)
- [ ] Đã tắt thông báo (Slack, Email) để tránh bị gián đoạn
- [ ] Font size trong VS Code đủ lớn để audience nhìn rõ
- [ ] Terminal font size cũng đã tăng lên

---

## PHỤ LỤC – COMMANDS THAM KHẢO

### Các lệnh Flutter Test

```bash
# Chạy tất cả tests
flutter test

# Chạy test của 1 file cụ thể
flutter test test/unit/task_model_test.dart

# Chạy tests trong 1 folder
flutter test test/unit/

# Chạy với coverage report
flutter test --coverage

# Chạy test và xem output detail
flutter test --verbose

# Chạy tests theo tên (regex)
flutter test --name "should toggle"
```

### Các lệnh Flutter Run

```bash
# Chạy app (debug mode)
flutter run

# Chạy app (release mode - optimized)
flutter run --release

# Chạy app trên device cụ thể
flutter run -d <device_id>

# Chạy app với hot reload enabled (mặc định)
flutter run

# Build APK
flutter build apk

# Build cho iOS
flutter build ios
```

### Shortcuts trong Flutter Run

Khi app đang chạy, dùng shortcuts trong Terminal:

- `r` — Hot reload (fast)
- `R` — Hot restart (full)
- `h` — List all shortcuts
- `c` — Clear console
- `q` — Quit app

---

## KẾT LUẬN

### Tóm tắt Message chính

1. **Testing không phải là tùy chọn** – là bắt buộc cho app production
2. **Testing Pyramid** – Unit nhiều nhất, Integration ít nhất
3. **AAA Pattern** – giúp test dễ đọc và maintain
4. **DevTools** – công cụ không thể thiếu để debug và optimize
5. **Kiến trúc phân tầng** – làm testing dễ dàng hơn rất nhiều

### Câu Kết thúc Demo

> "Testing & Debugging không chỉ là kỹ năng kỹ thuật, mà còn là mindset. Một developer giỏi không phải là người viết code ít bug nhất, mà là người biết cách tìm và fix bugs nhanh nhất. Và testing cùng debugging tools chính là chìa khóa để làm được điều đó. Cảm ơn mọi người đã theo dõi!"

---

**Chúc bạn thuyết trình thành công! 🚀**

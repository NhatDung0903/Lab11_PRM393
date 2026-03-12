# Taskly App - Lab 11

**Module 11: Testing & Debugging in Flutter**

A comprehensive Flutter application demonstrating testing best practices, debugging techniques, and clean architecture.

---

## 📋 Project Overview

Taskly App is a task management application built specifically to demonstrate:
- **Unit Testing** - Testing business logic and data layer
- **Widget Testing** - Testing UI components and interactions
- **Navigation Testing** - Testing screen transitions
- **Integration Testing** - Testing complete user flows
- **DevTools Debugging** - Performance monitoring and widget inspection
- **Clean Architecture** - Separation of concerns for testability

---

## 🏗️ Architecture

The project follows a clean, layered architecture:

```
┌─────────────────────────────────────────┐
│           UI Layer                      │
│  (Screens & Widgets)                    │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│         State Layer                     │
│  (Provider - ChangeNotifier)            │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│         Data Layer                      │
│  (Repository - In-memory)               │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│         Model Layer                     │
│  (Task - Business Logic)                │
└─────────────────────────────────────────┘
```

### Layer Responsibilities

- **UI Layer**: Displays data, handles user input
- **State Layer**: Manages app state, notifies UI of changes
- **Data Layer**: CRUD operations, data storage
- **Model Layer**: Business logic, data validation

---

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── app/
│   └── taskly_app.dart         # Root app widget with Provider setup
├── core/
│   ├── app_keys.dart           # Centralized keys for testing
│   └── demo_notes.dart         # Presentation demo notes
├── models/
│   └── task.dart               # Task model with business logic
├── repository/
│   └── task_repository.dart    # Data layer with CRUD operations
├── providers/
│   └── task_provider.dart      # State management layer
├── screens/
│   ├── task_list_screen.dart   # Main screen - task list
│   └── task_detail_screen.dart # Detail screen - edit task
└── widgets/
    ├── empty_task_state.dart   # Empty state component
    ├── task_input_bar.dart     # Add task input component
    ├── task_list_view.dart     # List view component
    └── task_tile.dart          # Individual task tile component

test/
├── helpers/
│   ├── test_app.dart           # Test wrapper for widget tests
│   └── seeded_test_app.dart    # Test wrapper with seed data
├── unit/
│   ├── task_model_test.dart    # LAB 11.1 - Unit tests for Task model
│   └── task_repository_test.dart # LAB 11.1 - Unit tests for Repository
└── widget/
    ├── task_list_widget_test.dart    # LAB 11.2 - Widget tests
    ├── task_navigation_test.dart     # LAB 11.3 - Navigation tests
    └── task_integration_test.dart    # LAB 11.4 - Integration tests
```

---

## 🎯 Lab Requirements Mapping

### LAB 11.1 – Unit Testing

**Files:**
- `test/unit/task_model_test.dart`
- `test/unit/task_repository_test.dart`

**What's Tested:**
- ✅ Task default completed value (false)
- ✅ Task toggle() method (false ↔ true)
- ✅ Repository addTask()
- ✅ Repository deleteTask()
- ✅ Repository updateTask()

**AAA Pattern:** All tests follow Arrange-Act-Assert with clear comments.

---

### LAB 11.2 – Widget Testing

**File:** `test/widget/task_list_widget_test.dart`

**What's Tested:**
- ✅ Empty state displays "No tasks yet. Add one!"
- ✅ Add task flow: enter text → tap add → UI updates
- ✅ Multiple tasks: add two tasks → both visible
- ✅ Input field clears after adding task
- ✅ Delete task removes it from UI
- ✅ Toggle task completion updates checkbox

**Tools Used:** `pumpWidget()`, `enterText()`, `tap()`, `pump()`

---

### LAB 11.3 – Navigation Testing

**File:** `test/widget/task_navigation_test.dart`

**What's Tested:**
- ✅ Seed repository with task
- ✅ Tap task in list
- ✅ Navigate to detail screen
- ✅ Verify AppBar title: "Task Detail"
- ✅ Verify detailTitleField exists
- ✅ Navigate back to list

**Tools Used:** `pumpAndSettle()` for animations

---

### LAB 11.4 – Integration Testing

**File:** `test/widget/task_integration_test.dart`

**What's Tested:**
- ✅ Full flow: Add "Original title" → Tap → Edit → "Updated title" → Save → Verify
- ✅ State persistence across navigation
- ✅ Multiple edits in sequence
- ✅ Task completion toggle persists
- ✅ Description field persists

---

### LAB 11.4 – DevTools Debugging

**Files:**
- `lib/core/demo_notes.dart` - Demo points documentation
- `DEBUGGING_REPORT.md` - Debugging scenarios and solutions

**Demo Points:**
- Widget tree inspection
- Performance monitoring (rebuilds)
- Layout constraint visualization
- State management debugging

---

### LAB 11.5 – Final Consolidation

**Deliverables:**
- ✅ Organized test structure
- ✅ All tests pass with `flutter test`
- ✅ TEST_SUMMARY.md - Test coverage summary
- ✅ DEBUGGING_REPORT.md - Debugging guide
- ✅ README.md - This file

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.10.0 or later)
- Dart SDK (3.10.4 or later)
- IDE (VS Code or Android Studio)

### Installation

1. **Clone or navigate to project directory:**
   ```bash
   cd lab11
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

4. **Run all tests:**
   ```bash
   flutter test
   ```

5. **Run specific test file:**
   ```bash
   flutter test test/unit/task_model_test.dart
   flutter test test/widget/task_list_widget_test.dart
   ```

6. **Run tests with coverage:**
   ```bash
   flutter test --coverage
   ```

---

## 🧪 Testing Guide

### Test Categories

#### Unit Tests (Business Logic & Data)
```bash
flutter test test/unit/
```
- Pure Dart testing
- No UI dependencies
- Fast execution
- High code coverage

#### Widget Tests (UI Components)
```bash
flutter test test/widget/
```
- UI interaction testing
- No device required
- Simulated environment
- Medium execution speed

#### Integration Tests (Complete Flows)
```bash
flutter test test/widget/task_integration_test.dart
```
- End-to-end scenarios
- Multi-screen flows
- State persistence validation

---

## 🎓 Module 11 Theory Mapping

### Testing Pyramid

```
        ▲
       /E2E\          Few - Slow - Expensive
      /─────\
     / Widget \       Some - Medium - Moderate
    /─────────\
   /   Unit    \      Many - Fast - Cheap
  /─────────────\
```

**This Project:**
- **Unit Tests**: 8 tests (2 files)
- **Widget Tests**: 10 tests (2 files)
- **Integration Tests**: 5 tests (1 file)

### AAA Pattern

All tests follow the AAA pattern:

```dart
test('descriptive test name', () {
  // Arrange - Set up test data
  final task = Task(title: 'Test');
  
  // Act - Execute the operation
  final toggled = task.toggle();
  
  // Assert - Verify the result
  expect(toggled.completed, true);
});
```

### Clean Architecture Benefits

1. **Testability**: Each layer can be tested independently
2. **Maintainability**: Changes in one layer don't affect others
3. **Readability**: Clear separation of concerns
4. **Scalability**: Easy to add new features

---

## 🐛 Debugging with DevTools

### Launch DevTools

While the app is running:
```bash
flutter run
# Then press 'w' to open DevTools in browser
```

### Key DevTools Features

#### 1. Widget Inspector
- **What:** Visual widget tree exploration
- **Demo:** Inspect `TaskListScreen` structure
- **Find:** Locate `ListView`, `TaskTile`, `Checkbox` hierarchy

#### 2. Performance Tab
- **What:** Monitor frame rendering and rebuilds
- **Demo:** Add multiple tasks, observe notifyListeners() impact
- **Find:** Timeline showing rebuild cascade

#### 3. Layout Explorer
- **What:** Visualize constraints and sizes
- **Demo:** Inspect `TextField` constraints
- **Find:** Layout overflow warnings

#### 4. Logging
- **What:** Debug print statements
- **Demo:** Add debug prints in Provider methods
- **Find:** Real-time log output

---

## 📝 Features

### Current Features
- ✅ Add tasks with title
- ✅ Edit task title and description
- ✅ Toggle task completion status
- ✅ Delete tasks
- ✅ Navigate between list and detail screens
- ✅ Empty state handling
- ✅ Persistent state management

### Testing Features
- ✅ Centralized test keys
- ✅ Test helper utilities
- ✅ Seeded test data support
- ✅ Deterministic tests
- ✅ Comprehensive coverage

---

## 🎤 Presentation Demo Flow

### 1. Architecture Explanation (2 minutes)
- Show project structure
- Explain layer separation
- Highlight testability benefits

### 2. Unit Test Demo (3 minutes)
- Open `test/unit/task_model_test.dart`
- Run tests, show green results
- Explain AAA pattern
- Show toggle() test logic

### 3. Widget Test Demo (4 minutes)
- Open `test/widget/task_list_widget_test.dart`
- Run test: "should add task when user enters text and taps add"
- Explain pumpWidget, enterText, tap
- Show how test verifies UI updates

### 4. Navigation Test Demo (3 minutes)
- Open `test/widget/task_navigation_test.dart`
- Show seedTasks setup
- Explain pumpAndSettle for animations
- Demonstrate multi-screen testing

### 5. Integration Test Demo (3 minutes)
- Open `test/widget/task_integration_test.dart`
- Show full flow test
- Explain end-to-end validation
- Run test, show success

### 6. DevTools Demo (5 minutes)
- Launch app with `flutter run`
- Open DevTools
- **Widget Inspector:** Show task tile structure
- **Performance:** Add tasks, show rebuilds
- **Layout:** Discuss potential overflow scenarios

### 7. Q&A (5 minutes)

**Total: ~25 minutes**

---

## 📚 Key Concepts Demonstrated

### Testing Best Practices
- ✅ Test isolation (fresh instances)
- ✅ Deterministic tests (no randomness)
- ✅ Clear test names
- ✅ AAA pattern consistency
- ✅ Minimal test setup
- ✅ Comprehensive assertions

### Flutter Testing Tools
- ✅ `flutter_test` package
- ✅ `WidgetTester` for UI tests
- ✅ `expect()` assertions
- ✅ `find` locators (byKey, byType, text)
- ✅ `pump()` and `pumpAndSettle()`

### Clean Code Principles
- ✅ Single Responsibility Principle
- ✅ Dependency Injection
- ✅ Separation of Concerns
- ✅ DRY (Don't Repeat Yourself)
- ✅ Clear naming conventions

---

## 🔧 Troubleshooting

### Tests Failing?

1. **Ensure dependencies are installed:**
   ```bash
   flutter pub get
   ```

2. **Clear build cache:**
   ```bash
   flutter clean
   flutter pub get
   ```

3. **Check Flutter version:**
   ```bash
   flutter --version
   ```

4. **Run tests with verbose output:**
   ```bash
   flutter test --verbose
   ```

### App Not Running?

1. **Check device/emulator:**
   ```bash
   flutter devices
   ```

2. **Hot reload often:**
   - Press `r` in terminal or use IDE hot reload

3. **Check for errors:**
   ```bash
   flutter analyze
   ```

---

## 📖 Additional Resources

- **Flutter Testing Documentation:** https://docs.flutter.dev/testing
- **Provider Package:** https://pub.dev/packages/provider
- **DevTools Guide:** https://docs.flutter.dev/tools/devtools
- **Testing Best Practices:** https://docs.flutter.dev/testing/best-practices

---

## 👨‍💻 Development Notes

### Adding New Features

1. **Add model logic** → Write unit tests
2. **Update repository** → Write repository tests
3. **Update provider** → Provider tested via widget tests
4. **Update UI** → Write widget tests
5. **Add navigation** → Write navigation tests
6. **Test full flow** → Write integration tests

### Test Coverage Goals

- **Unit Tests:** >90% coverage for models and repositories
- **Widget Tests:** All user interactions covered
- **Integration Tests:** All critical user journeys covered

---

## 📄 License

This project is created for educational purposes as part of Module 11: Testing & Debugging in Flutter.

---

## ✅ Lab Completion Checklist

- [x] LAB 11.1: Unit tests for Task model
- [x] LAB 11.1: Unit tests for TaskRepository
- [x] LAB 11.2: Widget tests for empty state
- [x] LAB 11.2: Widget tests for add task flow
- [x] LAB 11.2: Widget tests for multiple tasks
- [x] LAB 11.3: Navigation tests with seeded data
- [x] LAB 11.3: Verify Task Detail screen elements
- [x] LAB 11.4: Integration test - add, edit, save flow
- [x] LAB 11.4: DevTools debugging documentation
- [x] LAB 11.5: Organized test structure
- [x] LAB 11.5: All tests pass consistently
- [x] LAB 11.5: Documentation complete

---

**Ready to demonstrate testing best practices! 🚀**


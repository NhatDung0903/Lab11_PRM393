// Basic smoke test for Taskly App
//
// For comprehensive tests, see:
// - test/unit/task_model_test.dart
// - test/unit/task_repository_test.dart
// - test/widget/task_list_widget_test.dart
// - test/widget/task_navigation_test.dart
// - test/widget/task_integration_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:lab11/app/taskly_app.dart';

void main() {
  testWidgets('Taskly App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TasklyApp());

    // Verify that our app starts with the correct title.
    expect(find.text('Task List'), findsOneWidget);
    
    // Verify empty state is shown initially.
    expect(find.text('No tasks yet. Add one!'), findsOneWidget);
  });
}

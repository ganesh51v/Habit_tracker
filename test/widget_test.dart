import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:habit_tracker/providers/habit_provider.dart';
import 'package:habit_tracker/main.dart';

void main() {
  testWidgets('App shell renders title', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => HabitProvider(),
        child: const HabitTrackerApp(),
      ),
    );

    expect(find.text('Habit Tracker'), findsOneWidget);
  });
}

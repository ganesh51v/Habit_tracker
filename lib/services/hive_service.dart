import 'package:hive_flutter/hive_flutter.dart';

import '../models/habit.dart';

class HiveService {
  HiveService._();

  static final HiveService instance = HiveService._();
  static const String _boxName = 'habits_box';

  late final Box<dynamic> _habitBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _habitBox = await Hive.openBox<dynamic>(_boxName);
  }

  List<Habit> getHabits() {
    final habits = _habitBox.values
        .map((entry) => Habit.fromMap(Map<String, dynamic>.from(entry as Map)))
        .toList();

    habits.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return habits;
  }

  Future<void> saveHabit(Habit habit) async {
    await _habitBox.put(habit.id, habit.toMap());
  }

  Future<void> deleteHabit(String habitId) async {
    await _habitBox.delete(habitId);
  }
}

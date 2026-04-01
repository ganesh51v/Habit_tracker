import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../services/hive_service.dart';

enum HabitStatusFilter { all, completedToday, pendingToday }

class HabitProvider extends ChangeNotifier {
  HabitProvider({HiveService? hiveService}) : _hiveService = hiveService;

  final HiveService? _hiveService;
  final List<Habit> _habits = <Habit>[];

  String _categoryFilter = 'All';
  HabitStatusFilter _statusFilter = HabitStatusFilter.all;

  UnmodifiableListView<Habit> get habits => UnmodifiableListView(_habits);

  String get categoryFilter => _categoryFilter;
  HabitStatusFilter get statusFilter => _statusFilter;

  List<String> get categories {
    final collectedCategories = <String>{'All'};
    for (final habit in _habits) {
      collectedCategories.add(habit.category);
    }
    final result = collectedCategories.toList()..sort();
    if (result.remove('All')) {
      result.insert(0, 'All');
    }
    return result;
  }

  List<Habit> get filteredHabits {
    final today = DateTime.now();

    return _habits.where((habit) {
      final matchesCategory =
          _categoryFilter == 'All' ||
          habit.category.toLowerCase() == _categoryFilter.toLowerCase();
      final isDoneToday = habit.isCompletedOn(today);

      final matchesStatus = switch (_statusFilter) {
        HabitStatusFilter.all => true,
        HabitStatusFilter.completedToday => isDoneToday,
        HabitStatusFilter.pendingToday => !isDoneToday,
      };

      return matchesCategory && matchesStatus;
    }).toList();
  }

  double get todayCompletionPercent {
    if (_habits.isEmpty) {
      return 0;
    }

    final doneCount = _habits
        .where((habit) => habit.isCompletedOn(DateTime.now()))
        .length;
    return doneCount / _habits.length;
  }

  double get weeklyCompletionPercent {
    if (_habits.isEmpty) {
      return 0;
    }

    final today = Habit.normalizeDate(DateTime.now());
    var completedEntries = 0;

    for (final habit in _habits) {
      for (var offset = 0; offset < 7; offset++) {
        final date = today.subtract(Duration(days: offset));
        if (habit.isCompletedOn(date)) {
          completedEntries++;
        }
      }
    }

    final totalEntries = _habits.length * 7;
    if (totalEntries == 0) {
      return 0;
    }

    return completedEntries / totalEntries;
  }

  int get habitsCompletedToday {
    return _habits.where((habit) => habit.isCompletedOn(DateTime.now())).length;
  }

  Future<void> loadHabits() async {
    _habits.clear();

    if (_hiveService != null) {
      _habits.addAll(_hiveService.getHabits());
    }

    notifyListeners();
  }

  Future<void> addHabit(Habit habit) async {
    _habits.add(habit);
    await _hiveService?.saveHabit(habit);
    notifyListeners();
  }

  Future<void> updateHabit(Habit updatedHabit) async {
    final index = _habits.indexWhere((habit) => habit.id == updatedHabit.id);
    if (index == -1) {
      return;
    }

    _habits[index] = updatedHabit;
    await _hiveService?.saveHabit(updatedHabit);
    notifyListeners();
  }

  Future<void> deleteHabit(String habitId) async {
    _habits.removeWhere((habit) => habit.id == habitId);
    await _hiveService?.deleteHabit(habitId);
    notifyListeners();
  }

  Future<void> markHabitForDate({
    required String habitId,
    required DateTime date,
    required bool completed,
  }) async {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return;
    }

    final updatedHabit = _habits[index].toggleForDate(date, completed);
    _habits[index] = updatedHabit;
    await _hiveService?.saveHabit(updatedHabit);
    notifyListeners();
  }

  void setCategoryFilter(String filter) {
    _categoryFilter = filter;
    notifyListeners();
  }

  void setStatusFilter(HabitStatusFilter filter) {
    _statusFilter = filter;
    notifyListeners();
  }
}

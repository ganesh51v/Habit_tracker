import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.initialHabitId});

  final String? initialHabitId;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  String _selectedHabitId = 'all';

  @override
  void initState() {
    super.initState();
    _focusedDay = Habit.normalizeDate(DateTime.now());
    _selectedDay = _focusedDay;
    _selectedHabitId = widget.initialHabitId ?? 'all';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: Consumer<HabitProvider>(
        builder: (context, provider, _) {
          final habits = provider.habits;
          final validIds = habits.map((habit) => habit.id).toSet();
          if (_selectedHabitId != 'all' &&
              !validIds.contains(_selectedHabitId)) {
            _selectedHabitId = 'all';
          }

          final selectedEvents = _eventNamesForDay(habits, _selectedDay);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedHabitId,
                decoration: const InputDecoration(
                  labelText: 'History for',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: 'all',
                    child: Text('All habits'),
                  ),
                  ...habits.map(
                    (habit) => DropdownMenuItem<String>(
                      value: habit.id,
                      child: Text(habit.name),
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedHabitId = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: TableCalendar<String>(
                    firstDay: DateTime.now().subtract(
                      const Duration(days: 3650),
                    ),
                    lastDay: DateTime.now().add(const Duration(days: 3650)),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) {
                      return isSameDay(day, _selectedDay);
                    },
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = Habit.normalizeDate(selectedDay);
                        _focusedDay = Habit.normalizeDate(focusedDay);
                      });
                    },
                    eventLoader: (day) => _eventNamesForDay(habits, day),
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                    calendarStyle: CalendarStyle(
                      markerDecoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Completed on ${DateFormat('EEE, MMM d, yyyy').format(_selectedDay)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (selectedEvents.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No habits completed on this date.'),
                  ),
                )
              else
                ...selectedEvents.map(
                  (eventName) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(eventName),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  List<String> _eventNamesForDay(List<Habit> habits, DateTime day) {
    final normalizedDay = Habit.normalizeDate(day);
    final results = <String>[];

    for (final habit in habits) {
      final shouldInclude =
          _selectedHabitId == 'all' || _selectedHabitId == habit.id;
      if (shouldInclude && habit.isCompletedOn(normalizedDay)) {
        results.add(habit.name);
      }
    }

    return results;
  }
}

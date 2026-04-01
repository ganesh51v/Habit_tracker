import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';
import 'add_edit_habit_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
        actions: [
          IconButton(
            tooltip: 'View history',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
              );
            },
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
      body: Consumer<HabitProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              _ProgressSection(provider: provider),
              _FilterSection(provider: provider),
              Expanded(
                child: provider.filteredHabits.isEmpty
                    ? _EmptyState(hasHabits: provider.habits.isNotEmpty)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: provider.filteredHabits.length,
                        itemBuilder: (context, index) {
                          final habit = provider.filteredHabits[index];
                          return _HabitCard(habit: habit);
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const AddEditHabitScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection({required this.provider});

  final HabitProvider provider;

  @override
  Widget build(BuildContext context) {
    final todayPercent = provider.todayCompletionPercent;
    final weeklyPercent = provider.weeklyCompletionPercent;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text(
              'Today: ${provider.habitsCompletedToday}/${provider.habits.length} habits',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            _ProgressLine(label: 'Daily progress', value: todayPercent),
            _ProgressLine(label: 'Last 7 days', value: weeklyPercent),
            Text(
              'Weekly completion: ${(weeklyPercent * 100).toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({required this.provider});

  final HabitProvider provider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: provider.categoryFilter,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: provider.categories
                  .map(
                    (category) => DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  provider.setCategoryFilter(value);
                }
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonFormField<HabitStatusFilter>(
              initialValue: provider.statusFilter,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(
                  value: HabitStatusFilter.all,
                  child: Text('All'),
                ),
                DropdownMenuItem(
                  value: HabitStatusFilter.completedToday,
                  child: Text('Completed'),
                ),
                DropdownMenuItem(
                  value: HabitStatusFilter.pendingToday,
                  child: Text('Pending'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  provider.setStatusFilter(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<HabitProvider>();
    final isDoneToday = habit.isCompletedOn(DateTime.now());
    final sevenDayRate = habit.completionRateForLastDays(7);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: Checkbox(
            value: isDoneToday,
            onChanged: (value) {
              provider.markHabitForDate(
                habitId: habit.id,
                date: DateTime.now(),
                completed: value ?? false,
              );
            },
          ),
          title: Text(habit.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              if ((habit.description ?? '').trim().isNotEmpty)
                Text(habit.description!.trim()),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  Chip(
                    label: Text('Streak: ${habit.currentStreak} day(s)'),
                    visualDensity: VisualDensity.compact,
                  ),
                  Chip(
                    label: Text(habit.category),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LinearProgressIndicator(value: sevenDayRate),
                  const SizedBox(height: 4),
                  Text(
                    '7-day progress: ${(sevenDayRate * 100).toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (action) async {
              if (action == 'edit') {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => AddEditHabitScreen(existingHabit: habit),
                  ),
                );
              }

              if (action == 'history' && context.mounted) {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => HistoryScreen(initialHabitId: habit.id),
                  ),
                );
              }

              if (action == 'delete' && context.mounted) {
                final shouldDelete = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) {
                    return AlertDialog(
                      title: const Text('Delete habit'),
                      content: Text(
                        'Are you sure you want to delete "${habit.name}"?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    );
                  },
                );

                if (shouldDelete ?? false) {
                  await provider.deleteHabit(habit.id);
                }
              }
            },
            itemBuilder: (context) {
              return const [
                PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
                PopupMenuItem<String>(
                  value: 'history',
                  child: Text('View history'),
                ),
                PopupMenuItem<String>(value: 'delete', child: Text('Delete')),
              ];
            },
          ),
        ),
      ),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(label),
        LinearProgressIndicator(value: value),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasHabits});

  final bool hasHabits;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          hasHabits
              ? 'No habits match the selected filters.'
              : 'No habits yet. Tap the + button to add your first habit.',
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

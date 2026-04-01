import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';

class AddEditHabitScreen extends StatefulWidget {
  const AddEditHabitScreen({super.key, this.existingHabit});

  final Habit? existingHabit;

  @override
  State<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends State<AddEditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    final existing = widget.existingHabit;
    if (existing != null) {
      _nameController.text = existing.name;
      _descriptionController.text = existing.description ?? '';
      _categoryController.text = existing.category;
    } else {
      _categoryController.text = 'General';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<HabitProvider>();
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final category = _categoryController.text.trim();

    final existing = widget.existingHabit;
    if (existing == null) {
      final habit = Habit(
        id: _uuid.v4(),
        name: name,
        description: description.isEmpty ? null : description,
        category: category.isEmpty ? 'General' : category,
        createdAt: DateTime.now(),
      );
      await provider.addHabit(habit);
    } else {
      final updated = existing.copyWith(
        name: name,
        description: description.isEmpty ? null : description,
        category: category.isEmpty ? 'General' : category,
      );
      await provider.updateHabit(updated);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.existingHabit != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditMode ? 'Edit Habit' : 'Add Habit')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Habit name *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Habit name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(),
                ),
                minLines: 2,
                maxLines: 4,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category (e.g., Study, Fitness)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(isEditMode ? 'Save Changes' : 'Create Habit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

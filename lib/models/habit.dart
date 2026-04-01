class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.createdAt,
    this.description,
    this.category = 'General',
    Set<String>? completedDateKeys,
  }) : completedDateKeys = completedDateKeys ?? <String>{};

  final String id;
  final String name;
  final String? description;
  final String category;
  final DateTime createdAt;
  final Set<String> completedDateKeys;

  bool isCompletedOn(DateTime date) {
    return completedDateKeys.contains(dateKey(date));
  }

  Habit toggleForDate(DateTime date, bool completed) {
    final updatedKeys = Set<String>.from(completedDateKeys);
    final key = dateKey(date);

    if (completed) {
      updatedKeys.add(key);
    } else {
      updatedKeys.remove(key);
    }

    return copyWith(completedDateKeys: updatedKeys);
  }

  int get currentStreak {
    var streak = 0;
    var cursor = normalizeDate(DateTime.now());

    while (completedDateKeys.contains(dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }

  double completionRateForLastDays(int numberOfDays) {
    if (numberOfDays <= 0) {
      return 0;
    }

    var completed = 0;
    final today = normalizeDate(DateTime.now());

    for (var offset = 0; offset < numberOfDays; offset++) {
      final day = today.subtract(Duration(days: offset));
      if (isCompletedOn(day)) {
        completed++;
      }
    }

    return completed / numberOfDays;
  }

  List<DateTime> get completedDates {
    final parsedDates = completedDateKeys
        .map(parseDateKey)
        .whereType<DateTime>()
        .toList();
    parsedDates.sort();
    return parsedDates;
  }

  Habit copyWith({
    String? name,
    String? description,
    String? category,
    DateTime? createdAt,
    Set<String>? completedDateKeys,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      completedDateKeys: completedDateKeys ?? this.completedDateKeys,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'completedDateKeys': completedDateKeys.toList(),
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    final rawKeys = (map['completedDateKeys'] as List<dynamic>? ?? <dynamic>[])
        .map((key) => key.toString())
        .toSet();

    return Habit(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      category: (map['category'] as String?) ?? 'General',
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      completedDateKeys: rawKeys,
    );
  }

  static DateTime normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static String dateKey(DateTime date) {
    final normalized = normalizeDate(date);
    final month = normalized.month.toString().padLeft(2, '0');
    final day = normalized.day.toString().padLeft(2, '0');
    return '${normalized.year}-$month-$day';
  }

  static DateTime? parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) {
      return null;
    }

    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return null;
    }

    return DateTime(year, month, day);
  }
}

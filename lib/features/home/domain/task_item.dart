import 'package:flutter/material.dart';
import 'package:taskflow/core/theme/app_theme.dart';

/// Categories used to visually group today's tasks.
enum TaskCategory {
  work('Work', AppTheme.appleBlue),
  personal('Personal', AppTheme.applePurple),
  health('Health', AppTheme.appleGreen),
  errands('Errands', AppTheme.appleOrange);

  const TaskCategory(this.label, this.color);

  final String label;
  final Color color;
}

/// Priority levels for a task.
enum TaskPriority {
  low('Low', AppTheme.appleGreen),
  medium('Medium', AppTheme.appleOrange),
  high('High', Color(0xFFFF3B30));

  const TaskPriority(this.label, this.color);

  final String label;
  final Color color;
}

/// Immutable domain model representing a single to-do item.
class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.category,
    required this.dueTime,
    this.description = '',
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final TaskCategory category;
  final TaskPriority priority;
  final DateTime? dueDate;
  final String dueTime;
  final bool isCompleted;

  /// Returns a copy of this task with only the specified fields changed.
  TaskItem copyWith({
    String? id,
    String? title,
    String? description,
    TaskCategory? category,
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
    String? dueTime,
    bool? isCompleted,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      dueTime: dueTime ?? this.dueTime,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  /// Creates a [TaskItem] from a Firestore or JSON map.
  factory TaskItem.fromMap(String id, Map<String, dynamic> data) {
    final categoryName = data['category'] as String? ?? TaskCategory.work.name;
    final category = TaskCategory.values.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => TaskCategory.work,
    );

    final priorityName =
        data['priority'] as String? ?? TaskPriority.medium.name;
    final priority = TaskPriority.values.firstWhere(
      (p) => p.name == priorityName,
      orElse: () => TaskPriority.medium,
    );

    final rawDueDate = data['dueDate'];
    DateTime? parsedDueDate;
    if (rawDueDate is String && rawDueDate.isNotEmpty) {
      parsedDueDate = DateTime.tryParse(rawDueDate);
    }

    return TaskItem(
      id: id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: category,
      priority: priority,
      dueDate: parsedDueDate,
      dueTime: data['dueTime'] as String? ?? 'Anytime',
      isCompleted: data['isCompleted'] as bool? ?? false,
    );
  }

  /// Serializes this task for Firestore or local JSON storage.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category.name,
      'priority': priority.name,
      'dueDate': dueDate?.toIso8601String(),
      'dueTime': dueTime,
      'isCompleted': isCompleted,
    };
  }
}

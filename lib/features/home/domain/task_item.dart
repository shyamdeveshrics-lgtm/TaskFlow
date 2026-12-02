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

/// Immutable domain model representing a single to-do item.
///
/// Using an immutable model with [copyWith] makes state updates predictable
/// in Riverpod and keeps the model ready for future Firebase serialization.
class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.category,
    required this.dueTime,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final TaskCategory category;
  final String dueTime;
  final bool isCompleted;

  /// Returns a copy of this task with only the specified fields changed.
  TaskItem copyWith({
    String? id,
    String? title,
    TaskCategory? category,
    String? dueTime,
    bool? isCompleted,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      dueTime: dueTime ?? this.dueTime,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

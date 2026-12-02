import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/features/home/data/sample_tasks.dart';
import 'package:taskflow/features/home/domain/task_item.dart';

/// Snapshot of today's task completion progress.
class TaskProgress {
  const TaskProgress({
    required this.completedCount,
    required this.totalCount,
  });

  final int completedCount;
  final int totalCount;

  /// Progress fraction between 0.0 and 1.0.
  double get ratio => totalCount == 0 ? 0.0 : completedCount / totalCount;

  /// Whole percentage from 0 to 100.
  int get percentage => (ratio * 100).round();
}

/// Manages the list of today's tasks for the Home Screen.
///
/// Later, this notifier can fetch from and sync with a Firebase repository
/// without changing any UI widgets.
class HomeTasksNotifier extends Notifier<List<TaskItem>> {
  int _idSequence = 0;

  @override
  List<TaskItem> build() => sampleTodayTasks;

  /// Toggles the completion state of the task matching [taskId].
  void toggleTask(String taskId) {
    state = [
      for (final task in state)
        if (task.id == taskId)
          task.copyWith(isCompleted: !task.isCompleted)
        else
          task,
    ];
  }

  /// Adds a new task to the top of today's task list.
  void addTask({
    required String title,
    required TaskCategory category,
    required String dueTime,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    final newTask = TaskItem(
      id: '${DateTime.now().microsecondsSinceEpoch}_${_idSequence++}',
      title: trimmedTitle,
      category: category,
      dueTime: dueTime.trim().isEmpty ? 'Anytime' : dueTime.trim(),
    );

    state = [newTask, ...state];
  }

  /// Removes the task matching [taskId] from today's task list.
  void deleteTask(String taskId) {
    state = [
      for (final task in state)
        if (task.id != taskId) task,
    ];
  }
}

/// Provides the reactive list of today's tasks.
final homeTasksProvider = NotifierProvider<HomeTasksNotifier, List<TaskItem>>(
  HomeTasksNotifier.new,
);

/// Derives today's completion summary from [homeTasksProvider].
final todayProgressProvider = Provider<TaskProgress>((ref) {
  final tasks = ref.watch(homeTasksProvider);
  final completed = tasks.where((task) => task.isCompleted).length;
  return TaskProgress(completedCount: completed, totalCount: tasks.length);
});

/// Tracks the currently active tab in the bottom navigation bar.
class SelectedNavIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) {
    state = index;
  }
}

final selectedNavIndexProvider =
    NotifierProvider<SelectedNavIndexNotifier, int>(
  SelectedNavIndexNotifier.new,
);

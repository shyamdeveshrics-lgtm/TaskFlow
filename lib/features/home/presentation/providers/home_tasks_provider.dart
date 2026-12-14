import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:taskflow/features/home/data/firestore_tasks_repository.dart';
import 'package:taskflow/features/home/data/local_tasks_storage.dart';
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

/// Provides the [FirestoreTasksRepository] for syncing tasks with Cloud Firestore.
final firestoreTasksRepositoryProvider = Provider<FirestoreTasksRepository>(
  (ref) => FirestoreTasksRepository(),
);

/// Provides the [LocalTasksStorage] for persisting tasks locally on the device.
final localTasksStorageProvider = Provider<LocalTasksStorage>(
  (ref) => LocalTasksStorage(),
);

/// Manages the list of today's tasks for the Home Screen, synced with Firestore
/// when signed in and persisted locally via [LocalTasksStorage].
class HomeTasksNotifier extends Notifier<List<TaskItem>> {
  int _idSequence = 0;
  StreamSubscription<List<TaskItem>>? _tasksSubscription;
  String? _activeUid;

  @override
  List<TaskItem> build() {
    ref.onDispose(() {
      _tasksSubscription?.cancel();
    });

    final user = ref.watch(authStateProvider).asData?.value;
    _activeUid = user?.uid;

    _tasksSubscription?.cancel();
    if (_activeUid != null) {
      final repository = ref.watch(firestoreTasksRepositoryProvider);
      _tasksSubscription = repository.watchTasks(_activeUid!).listen((tasks) {
        state = tasks;
        unawaited(ref.read(localTasksStorageProvider).saveTasks(tasks));
      });
      return const [];
    }

    unawaited(_loadLocalTasks());
    return sampleTodayTasks;
  }

  Future<void> _loadLocalTasks() async {
    final stored = await ref.read(localTasksStorageProvider).loadTasks();
    if (stored != null && _activeUid == null) {
      state = stored;
    }
  }

  void _persistLocalIfSignedOut() {
    if (_activeUid == null) {
      unawaited(ref.read(localTasksStorageProvider).saveTasks(state));
    }
  }

  /// Toggles the completion state of the task matching [taskId].
  void toggleTask(String taskId) {
    TaskItem? updated;
    state = [
      for (final task in state)
        if (task.id == taskId)
          updated = task.copyWith(isCompleted: !task.isCompleted)
        else
          task,
    ];

    _persistLocalIfSignedOut();

    final uid = _activeUid;
    if (uid != null && updated != null) {
      unawaited(
        ref
            .read(firestoreTasksRepositoryProvider)
            .toggleTask(uid, taskId, updated.isCompleted),
      );
    }
  }

  /// Adds a new task to the top of today's task list.
  void addTask({
    required String title,
    String description = '',
    required TaskCategory category,
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
    required String dueTime,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    final newTask = TaskItem(
      id: '${DateTime.now().microsecondsSinceEpoch}_${_idSequence++}',
      title: trimmedTitle,
      description: description.trim(),
      category: category,
      priority: priority,
      dueDate: dueDate,
      dueTime: dueTime.trim().isEmpty ? 'Anytime' : dueTime.trim(),
    );

    state = [newTask, ...state];
    _persistLocalIfSignedOut();

    final uid = _activeUid;
    if (uid != null) {
      unawaited(
        ref.read(firestoreTasksRepositoryProvider).addTask(uid, newTask),
      );
    }
  }

  /// Updates an existing task's title, description, category, priority, and due date/time.
  void editTask({
    required String taskId,
    required String title,
    String description = '',
    required TaskCategory category,
    required TaskPriority priority,
    DateTime? dueDate,
    required String dueTime,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    TaskItem? updated;
    state = [
      for (final task in state)
        if (task.id == taskId)
          updated = task.copyWith(
            title: trimmedTitle,
            description: description.trim(),
            category: category,
            priority: priority,
            dueDate: dueDate,
            clearDueDate: dueDate == null,
            dueTime: dueTime.trim().isEmpty ? 'Anytime' : dueTime.trim(),
          )
        else
          task,
    ];

    _persistLocalIfSignedOut();

    final uid = _activeUid;
    if (uid != null && updated != null) {
      unawaited(
        ref.read(firestoreTasksRepositoryProvider).updateTask(uid, updated),
      );
    }
  }

  /// Removes the task matching [taskId] from today's task list.
  void deleteTask(String taskId) {
    state = [
      for (final task in state)
        if (task.id != taskId) task,
    ];

    _persistLocalIfSignedOut();

    final uid = _activeUid;
    if (uid != null) {
      unawaited(
        ref.read(firestoreTasksRepositoryProvider).deleteTask(uid, taskId),
      );
    }
  }

  /// Removes all completed tasks from the list.
  void clearCompletedTasks() {
    final completedIds = [
      for (final task in state)
        if (task.isCompleted) task.id,
    ];
    if (completedIds.isEmpty) return;

    state = [
      for (final task in state)
        if (!task.isCompleted) task,
    ];

    _persistLocalIfSignedOut();

    final uid = _activeUid;
    if (uid != null) {
      final repo = ref.read(firestoreTasksRepositoryProvider);
      for (final id in completedIds) {
        unawaited(repo.deleteTask(uid, id));
      }
    }
  }

  /// Restores the initial sample tasks when signed out (or adds them in local mode).
  void resetSampleTasks() {
    state = sampleTodayTasks;
    _persistLocalIfSignedOut();

    final uid = _activeUid;
    if (uid != null) {
      final repo = ref.read(firestoreTasksRepositoryProvider);
      for (final task in sampleTodayTasks) {
        unawaited(repo.addTask(uid, task));
      }
    }
  }
}

/// Controls whether completed tasks are displayed in the Today list.
class ShowCompletedTasksNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void setVisible(bool value) {
    state = value;
  }
}

final showCompletedTasksProvider =
    NotifierProvider<ShowCompletedTasksNotifier, bool>(
  ShowCompletedTasksNotifier.new,
);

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

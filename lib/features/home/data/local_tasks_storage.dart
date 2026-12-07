import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/features/home/domain/task_item.dart';

/// Persists tasks locally on the device using [SharedPreferences].
class LocalTasksStorage {
  static const String _storageKey = 'taskflow_local_tasks_v1';

  /// Loads saved tasks from local storage, or `null` if none have been saved yet.
  Future<List<TaskItem>?> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return null;

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((entry) {
      final map = Map<String, dynamic>.from(entry as Map);
      final id = map['id'] as String? ?? '';
      return TaskItem.fromMap(id, map);
    }).toList();
  }

  /// Saves [tasks] to local storage.
  Future<void> saveTasks(List<TaskItem> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode([
      for (final task in tasks) {'id': task.id, ...task.toMap()},
    ]);
    await prefs.setString(_storageKey, encoded);
  }
}

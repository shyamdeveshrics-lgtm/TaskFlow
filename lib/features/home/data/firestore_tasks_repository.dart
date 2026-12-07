import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taskflow/features/home/domain/task_item.dart';

/// Persists and streams a user's tasks in Cloud Firestore under `users/{uid}/tasks`.
class FirestoreTasksRepository {
  FirestoreTasksRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _tasksCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('tasks');
  }

  /// Streams tasks for [uid] ordered from newest to oldest.
  Stream<List<TaskItem>> watchTasks(String uid) {
    return _tasksCollection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              TaskItem.fromMap(doc.id, doc.data()),
          ],
        );
  }

  /// Creates a new task document in Firestore.
  Future<void> addTask(String uid, TaskItem task) async {
    await _tasksCollection(uid).doc(task.id).set({
      ...task.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Updates an existing task's editable fields in Firestore.
  Future<void> updateTask(String uid, TaskItem task) async {
    await _tasksCollection(uid).doc(task.id).update(task.toMap());
  }

  /// Updates the completion flag for [taskId].
  Future<void> toggleTask(String uid, String taskId, bool isCompleted) async {
    await _tasksCollection(uid).doc(taskId).update({
      'isCompleted': isCompleted,
    });
  }

  /// Deletes the task document matching [taskId].
  Future<void> deleteTask(String uid, String taskId) async {
    await _tasksCollection(uid).doc(taskId).delete();
  }
}

import 'package:taskflow/features/home/domain/task_item.dart';

/// Initial in-memory sample tasks used before connecting Firebase.
const List<TaskItem> sampleTodayTasks = [
  TaskItem(
    id: '1',
    title: 'Review product design mockups',
    category: TaskCategory.work,
    dueTime: '09:30 AM',
    isCompleted: true,
  ),
  TaskItem(
    id: '2',
    title: 'Daily standup with engineering team',
    category: TaskCategory.work,
    dueTime: '11:00 AM',
    isCompleted: true,
  ),
  TaskItem(
    id: '3',
    title: '30-minute afternoon walk',
    category: TaskCategory.health,
    dueTime: '01:30 PM',
  ),
  TaskItem(
    id: '4',
    title: 'Plan Firebase Firestore schema',
    category: TaskCategory.work,
    dueTime: '04:00 PM',
  ),
  TaskItem(
    id: '5',
    title: 'Pick up groceries for dinner',
    category: TaskCategory.errands,
    dueTime: '06:15 PM',
  ),
];

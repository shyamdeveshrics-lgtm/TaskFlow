import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:taskflow/features/home/domain/task_item.dart';
import 'package:taskflow/features/home/presentation/providers/home_tasks_provider.dart';
import 'package:taskflow/features/home/presentation/widgets/add_task_sheet.dart';
import 'package:taskflow/features/home/presentation/widgets/greeting_header.dart';
import 'package:taskflow/features/home/presentation/widgets/task_card.dart';
import 'package:taskflow/features/home/presentation/widgets/today_progress_card.dart';

/// Main Home Screen for TaskFlow featuring today's overview, tasks, FAB,
/// and an Apple-inspired bottom navigation bar.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openTaskSheet(BuildContext context, {TaskItem? initialTask}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddTaskSheet(initialTask: initialTask),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedNavIndexProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: switch (selectedIndex) {
              0 => const _TodayTabContent(),
              1 => _UpcomingTabContent(
                  onScheduleTask: () => _openTaskSheet(context),
                ),
              _ => const _SettingsTabContent(),
            },
          ),
        ),
      ),
      floatingActionButton: selectedIndex != 2
          ? FloatingActionButton.extended(
              onPressed: () => _openTaskSheet(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              icon: const Icon(CupertinoIcons.add, size: 20),
              label: const Text(
                'New Task',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppTheme.cardBorder, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            ref.read(selectedNavIndexProvider.notifier).select(index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(CupertinoIcons.check_mark_circled),
              selectedIcon: Icon(
                CupertinoIcons.check_mark_circled_solid,
                color: AppTheme.appleBlue,
              ),
              label: 'Today',
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.calendar),
              selectedIcon: Icon(
                CupertinoIcons.calendar_today,
                color: AppTheme.appleBlue,
              ),
              label: 'Upcoming',
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.gear),
              selectedIcon: Icon(
                CupertinoIcons.gear_solid,
                color: AppTheme.appleBlue,
              ),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayTabContent extends ConsumerWidget {
  const _TodayTabContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allTasks = ref.watch(homeTasksProvider);
    final showCompleted = ref.watch(showCompletedTasksProvider);
    final tasks = showCompleted
        ? allTasks
        : allTasks.where((t) => !t.isCompleted).toList();
    final progress = ref.watch(todayProgressProvider);
    final now = DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        GreetingHeader(currentDate: now),
        const SizedBox(height: 22),
        TodayProgressCard(progress: progress),
        const SizedBox(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Today's Tasks",
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: AppTheme.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.surfaceSecondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${tasks.length}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (tasks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Text(
                'No tasks yet. Tap "New Task" to add one.',
                style: TextStyle(
                  fontSize: 15,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          )
        else
          for (final task in tasks) ...[
            TaskCard(
              task: task,
              onToggle: () {
                ref.read(homeTasksProvider.notifier).toggleTask(task.id);
              },
              onEdit: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppTheme.background,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  builder: (_) => AddTaskSheet(initialTask: task),
                );
              },
              onDelete: () {
                ref.read(homeTasksProvider.notifier).deleteTask(task.id);
              },
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _UpcomingTabContent extends ConsumerWidget {
  const _UpcomingTabContent({required this.onScheduleTask});

  final VoidCallback onScheduleTask;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(homeTasksProvider);
    final scheduled = tasks.where((t) => t.dueDate != null).toList()
      ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    final unscheduledPending =
        tasks.where((t) => t.dueDate == null && !t.isCompleted).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Upcoming',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.7,
                color: AppTheme.textPrimary,
              ),
            ),
            TextButton.icon(
              onPressed: onScheduleTask,
              icon: const Icon(CupertinoIcons.calendar_badge_plus, size: 18),
              label: const Text('Schedule'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Tasks with a due date and pending items',
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Scheduled by Date',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        if (scheduled.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceSecondary,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            child: const Text(
              'No tasks with a specific due date yet. Tap "Schedule" or "New Task" and pick a due date.',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
          )
        else
          for (final task in scheduled) ...[
            TaskCard(
              task: task,
              onToggle: () {
                ref.read(homeTasksProvider.notifier).toggleTask(task.id);
              },
              onEdit: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppTheme.background,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  builder: (_) => AddTaskSheet(initialTask: task),
                );
              },
              onDelete: () {
                ref.read(homeTasksProvider.notifier).deleteTask(task.id);
              },
            ),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 24),
        Text(
          'Pending Anytime (${unscheduledPending.length})',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        if (unscheduledPending.isEmpty)
          const Text(
            'All unscheduled tasks are complete!',
            style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
          )
        else
          for (final task in unscheduledPending) ...[
            TaskCard(
              task: task,
              onToggle: () {
                ref.read(homeTasksProvider.notifier).toggleTask(task.id);
              },
              onEdit: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppTheme.background,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  builder: (_) => AddTaskSheet(initialTask: task),
                );
              },
              onDelete: () {
                ref.read(homeTasksProvider.notifier).deleteTask(task.id);
              },
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _SettingsTabContent extends ConsumerWidget {
  const _SettingsTabContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).asData?.value;
    final showCompleted = ref.watch(showCompletedTasksProvider);
    final tasks = ref.watch(homeTasksProvider);
    final completedCount = tasks.where((t) => t.isCompleted).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      children: [
        const Text(
          'Settings',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.surfaceSecondary,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.appleBlue.withValues(alpha: 0.14),
                backgroundImage:
                    user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                child: user?.photoURL == null
                    ? const Icon(
                        CupertinoIcons.person_fill,
                        color: AppTheme.appleBlue,
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.displayName ?? 'Local Device Mode',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? 'Tasks saved locally on this device',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: Material(
            color: AppTheme.surfaceSecondary,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: Column(
            children: [
              SwitchListTile.adaptive(
                title: const Text(
                  'Show completed tasks',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                subtitle: const Text(
                  'Display finished items in Today’s Tasks',
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
                value: showCompleted,
                activeTrackColor: AppTheme.appleBlue,
                onChanged: (value) {
                  ref
                      .read(showCompletedTasksProvider.notifier)
                      .setVisible(value);
                },
              ),
              const Divider(height: 1, color: AppTheme.cardBorder),
              ListTile(
                leading: const Icon(
                  CupertinoIcons.trash,
                  color: AppTheme.appleOrange,
                ),
                title: const Text(
                  'Clear completed tasks',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '$completedCount completed task(s)',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                onTap: completedCount == 0
                    ? null
                    : () {
                        ref
                            .read(homeTasksProvider.notifier)
                            .clearCompletedTasks();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cleared completed tasks'),
                          ),
                        );
                      },
              ),
              const Divider(height: 1, color: AppTheme.cardBorder),
              ListTile(
                leading: const Icon(
                  CupertinoIcons.arrow_counterclockwise,
                  color: AppTheme.appleBlue,
                ),
                title: const Text(
                  'Restore sample tasks',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                subtitle: const Text(
                  'Reset list to the default demo tasks',
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
                onTap: () {
                  ref.read(homeTasksProvider.notifier).resetSampleTasks();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Sample tasks restored'),
                    ),
                  );
                },
              ),
            ],
          ),
          ),
        ),
        if (user != null) ...[
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () async {
                await ref.read(authServiceProvider).signOut();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: BorderSide(color: Colors.red.withValues(alpha: 0.3)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(CupertinoIcons.square_arrow_right),
              label: const Text(
                'Sign Out',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

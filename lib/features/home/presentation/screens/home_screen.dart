import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/features/home/presentation/providers/home_tasks_provider.dart';
import 'package:taskflow/features/home/presentation/widgets/add_task_sheet.dart';
import 'package:taskflow/features/home/presentation/widgets/greeting_header.dart';
import 'package:taskflow/features/home/presentation/widgets/task_card.dart';
import 'package:taskflow/features/home/presentation/widgets/today_progress_card.dart';

/// Main Home Screen for TaskFlow featuring today's overview, tasks, FAB,
/// and an Apple-inspired bottom navigation bar.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openAddTaskSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const AddTaskSheet(),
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
              1 => const _ComingSoonView(
                  icon: CupertinoIcons.calendar,
                  title: 'Upcoming',
                  subtitle: 'Scheduled tasks will appear here next.',
                ),
              _ => const _ComingSoonView(
                  icon: CupertinoIcons.slider_horizontal_3,
                  title: 'Settings',
                  subtitle: 'Account & Firebase sync settings coming soon.',
                ),
            },
          ),
        ),
      ),
      floatingActionButton: selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => _openAddTaskSheet(context),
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
    final tasks = ref.watch(homeTasksProvider);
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

class _ComingSoonView extends StatelessWidget {
  const _ComingSoonView({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppTheme.surfaceSecondary,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, size: 30, color: AppTheme.appleBlue),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

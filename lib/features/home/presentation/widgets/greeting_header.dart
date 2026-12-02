import 'package:flutter/cupertino.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/core/utils/date_formatter.dart';

/// Displays the current date and a time-aware Apple-style greeting.
class GreetingHeader extends StatelessWidget {
  const GreetingHeader({
    super.key,
    required this.currentDate,
  });

  final DateTime currentDate;

  @override
  Widget build(BuildContext context) {
    final greeting = DateFormatter.greetingFor(currentDate);
    final formattedDate = DateFormatter.formatFullDate(currentDate);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formattedDate.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.appleBlue.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            CupertinoIcons.checkmark_alt,
            color: AppTheme.appleBlue,
            size: 22,
          ),
        ),
      ],
    );
  }
}

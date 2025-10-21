import 'package:flutter/material.dart';
import '../models/streak.dart';
import '../models/submission.dart';
import '../utils/theme.dart';

class StreakWidget extends StatelessWidget {
  final StreakData streak;
  final TodayStatus? todayStatus;

  const StreakWidget({
    super.key,
    required this.streak,
    this.todayStatus,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Title
            Text(
              'Daily Streak',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            // Streak emoji and count
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Emoji based on today's completion status
                Text(
                  (todayStatus?.isCompleted ?? streak.isTodayCompleted) ? '✅' : '⚠️',
                  style: const TextStyle(fontSize: 80),
                ),
                const SizedBox(width: 16),

                // Streak count
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${streak.currentStreak}',
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: (todayStatus?.isCompleted ?? streak.isTodayCompleted)
                            ? AppTheme.streakFlameColor
                            : Colors.grey,
                      ),
                    ),
                    Text(
                      streak.currentStreak == 1 ? 'day' : 'days',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Status indicator - Today's completion
            _buildStatusIndicator(context),

            const SizedBox(height: 8),

            // Longest streak
            Text(
              'Longest streak: ${streak.longestStreak} days',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = todayStatus?.isCompleted ?? streak.isTodayCompleted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppTheme.secondaryColor.withValues(alpha: 0.1)
            : AppTheme.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCompleted ? Icons.check_circle : Icons.cancel,
            color: isCompleted ? AppTheme.secondaryColor : AppTheme.errorColor,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            isCompleted
                ? 'Problem solved today ✅'
                : 'Solve a problem today ⚠️',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isCompleted ? AppTheme.secondaryColor : AppTheme.errorColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

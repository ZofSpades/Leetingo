import 'package:flutter/material.dart';
import '../models/stats.dart';
import '../utils/theme.dart';

class StatsCard extends StatelessWidget {
  final ProblemStats stats;

  const StatsCard({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Problems Solved',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            // Total solved
            Center(
              child: Column(
                children: [
                  Text(
                    '${stats.totalSolved}',
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Text(
                    'Total Solved',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Easy problems
            _buildDifficultyRow(
              context,
              'Easy',
              stats.easySolved,
              stats.easyTotal,
              AppTheme.easyColor,
              stats.easyProgress,
            ),
            const SizedBox(height: 16),

            // Medium problems
            _buildDifficultyRow(
              context,
              'Medium',
              stats.mediumSolved,
              stats.mediumTotal,
              AppTheme.mediumColor,
              stats.mediumProgress,
            ),
            const SizedBox(height: 16),

            // Hard problems
            _buildDifficultyRow(
              context,
              'Hard',
              stats.hardSolved,
              stats.hardTotal,
              AppTheme.hardColor,
              stats.hardProgress,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyRow(
    BuildContext context,
    String difficulty,
    int solved,
    int total,
    Color color,
    double progress,
  ) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Difficulty label and count
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              difficulty,
              style: theme.textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$solved / $total',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

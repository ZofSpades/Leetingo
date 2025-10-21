import 'package:flutter/material.dart';
import '../models/profile.dart';

class ProfileHeader extends StatelessWidget {
  final UserProfile profile;
  final String username;

  const ProfileHeader({
    super.key,
    required this.profile,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 40,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
              backgroundImage: profile.avatar != null && profile.avatar!.isNotEmpty
                  ? NetworkImage(profile.avatar!)
                  : null,
              child: profile.avatar == null || profile.avatar!.isEmpty
                  ? Icon(
                      Icons.person,
                      size: 40,
                      color: theme.colorScheme.primary,
                    )
                  : null,
            ),
            const SizedBox(width: 16),

            // User info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Username
                  Text(
                    username,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Real name (if available)
                  if (profile.realName != null && profile.realName!.isNotEmpty)
                    Text(
                      profile.realName!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  const SizedBox(height: 8),

                  // Ranking
                  Row(
                    children: [
                      Icon(
                        Icons.emoji_events,
                        size: 16,
                        color: Colors.amber[700],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Rank: ${_formatRanking(profile.ranking)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatRanking(int ranking) {
    if (ranking == 0) return 'N/A';
    
    if (ranking >= 1000000) {
      return '${(ranking / 1000000).toStringAsFixed(1)}M';
    } else if (ranking >= 1000) {
      return '${(ranking / 1000).toStringAsFixed(1)}K';
    }
    
    return ranking.toString();
  }
}

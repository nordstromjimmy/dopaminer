import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/level_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/activity_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider);
    final activities = ref.watch(activitiesProvider);

    final totalDp = userProfile.totalDp;
    final availableDp = userProfile.availableDp;
    final level = LevelConstants.getLevelFromTotalDp(totalDp);
    final progress = LevelConstants.getLevelProgress(totalDp);
    final isMaxLevel = LevelConstants.isMaxLevel(level);
    final nextLevelDp = LevelConstants.getDpForNextLevel(level);
    final currentLevelDp = LevelConstants.getDpForLevel(level);
    final dpIntoLevel = totalDp - currentLevelDp;
    final dpNeeded = nextLevelDp - currentLevelDp;

    final totalActivities = activities.length;
    final avgFeeling = totalActivities > 0
        ? activities.map((a) => a.feelingScore).reduce((a, b) => a + b) /
              totalActivities
        : 0.0;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text('Profile', style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 32),

              // Level card
              _LevelCard(
                level: level,
                progress: progress,
                isMaxLevel: isMaxLevel,
                dpIntoLevel: dpIntoLevel,
                dpNeeded: dpNeeded,
              ),
              const SizedBox(height: 16),

              // DP cards row
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Total DP Earned',
                      value: totalDp.toString(),
                      icon: Icons.bolt,
                      iconColor: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Available DP',
                      value: availableDp.toString(),
                      icon: Icons.savings_outlined,
                      iconColor: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Activity stats row
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Activities Logged',
                      value: totalActivities.toString(),
                      icon: Icons.check_circle_outline,
                      iconColor: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Avg Feeling Score',
                      value: totalActivities > 0
                          ? '${avgFeeling.toStringAsFixed(1)} / 10'
                          : '—',
                      icon: Icons.mood_outlined,
                      iconColor: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final int level;
  final double progress;
  final bool isMaxLevel;
  final int dpIntoLevel;
  final int dpNeeded;

  const _LevelCard({
    required this.level,
    required this.progress,
    required this.isMaxLevel,
    required this.dpIntoLevel,
    required this.dpNeeded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceLight),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary.withOpacity(0.2), AppColors.surface],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Level $level',
                style: Theme.of(
                  context,
                ).textTheme.displayMedium?.copyWith(color: AppColors.accent),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                ),
                child: const Icon(
                  Icons.bolt,
                  color: AppColors.accent,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.dpBarBackground,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.dpBar),
            ),
          ),
          const SizedBox(height: 10),

          // Progress label
          if (isMaxLevel)
            Text(
              'Max level reached!',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.accent),
            )
          else
            Text(
              '$dpIntoLevel / $dpNeeded DP to Level ${level + 1}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 12),
          Text(value, style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

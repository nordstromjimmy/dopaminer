import 'package:dopaminer/core/constants/level_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/activity_log.dart';
import '../../providers/activity_providers.dart';
import '../../shared/widgets/dp_result_modal.dart';

final _activityInputProvider = StateProvider<String>((ref) => '');
final _feelingScoreProvider = StateProvider<double>((ref) => 5);
final _isLoadingProvider = StateProvider<bool>((ref) => false);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feelingScore = ref.watch(_feelingScoreProvider);
    final isLoading = ref.watch(_isLoadingProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),

              Text(
                'What have you done today?',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Log any activity and earn Dopamine Points.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              TextField(
                controller: _controller,
                onChanged: (val) =>
                    ref.read(_activityInputProvider.notifier).state = val,
                minLines: 3,
                maxLines: 5,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: const InputDecoration(
                  hintText: 'e.g. Ran 8km this morning...',
                ),
              ),
              const SizedBox(height: 32),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'How did it feel?',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${feelingScore.round()} / 10',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.accent,
                  inactiveTrackColor: AppColors.surfaceLight,
                  thumbColor: AppColors.accent,
                  overlayColor: AppColors.accent.withOpacity(0.15),
                  trackHeight: 4,
                ),
                child: Slider(
                  value: feelingScore,
                  min: 1,
                  max: 10,
                  divisions: 9,
                  onChanged: (val) =>
                      ref.read(_feelingScoreProvider.notifier).state = val,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Rough', style: Theme.of(context).textTheme.bodyMedium),
                  Text(
                    'Amazing',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : () => _onSubmit(context, ref),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textPrimary,
                          ),
                        )
                      : const Text('Earn DP'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onSubmit(BuildContext context, WidgetRef ref) async {
    final activity = ref.read(_activityInputProvider);
    if (activity.trim().isEmpty) return;

    ref.read(_isLoadingProvider.notifier).state = true;

    try {
      final claude = ref.read(claudeServiceProvider);
      final result = await claude.calculateDp(
        activity: activity,
        feelingScore: ref.read(_feelingScoreProvider).round(),
      );

      // Save activity to Hive
      final log = ActivityLog(
        description: activity,
        feelingScore: ref.read(_feelingScoreProvider).round(),
        dpEarned: result.dpEarned,
        aiResponse: result.aiResponse,
        timestamp: DateTime.now(),
      );

      final levelBefore = LevelConstants.getLevelFromTotalDp(
        ref.read(userProfileProvider).totalDp,
      );

      await ref.read(activityRepositoryProvider).saveActivity(log);
      await ref.read(userRepositoryProvider).addDp(result.dpEarned);

      // Refresh providers
      ref.read(activitiesProvider.notifier).refresh();
      ref.read(userProfileProvider.notifier).refresh();

      final levelAfter = LevelConstants.getLevelFromTotalDp(
        ref.read(userProfileProvider).totalDp,
      );
      final leveledUp = levelAfter > levelBefore;

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (_) => DpResultModal(
            dpEarned: result.dpEarned,
            aiResponse: result.aiResponse,
            leveledUp: leveledUp,
            newLevel: leveledUp ? levelAfter : null,
          ),
        ).then((_) {
          _controller.clear();
          ref.read(_activityInputProvider.notifier).state = '';
          ref.read(_feelingScoreProvider.notifier).state = 5;
        });
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Something went wrong: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      ref.read(_isLoadingProvider.notifier).state = false;
    }
  }
}

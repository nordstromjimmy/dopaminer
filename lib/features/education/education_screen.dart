import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/education_article.dart';
import '../../providers/activity_providers.dart';
import 'article_screen.dart';

class EducationScreen extends ConsumerWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(educationProvider);
    final userProfile = ref.watch(userProfileProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Text('Learn', style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.bolt, color: AppColors.accent, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${userProfile.availableDp} DP available',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.accent),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.separated(
                  itemCount: articles.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _ArticleCard(
                    article: articles[index],
                    availableDp: userProfile.availableDp,
                    onUnlock: () => _onUnlock(context, ref, articles[index]),
                    onRead: () => _onRead(context, articles[index]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onRead(BuildContext context, EducationArticle article) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ArticleScreen(article: article)));
  }

  Future<void> _onUnlock(
    BuildContext context,
    WidgetRef ref,
    EducationArticle article,
  ) async {
    final availableDp = ref.read(userProfileProvider).availableDp;

    if (availableDp < article.dpCost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not enough DP to unlock this article.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Spend DP and unlock
    await ref.read(userRepositoryProvider).spendDp(article.dpCost);
    await ref.read(educationRepositoryProvider).unlockArticle(article);

    ref.read(userProfileProvider.notifier).refresh();
    ref.read(educationProvider.notifier).refresh();

    if (context.mounted) {
      _onRead(context, article);
    }
  }
}

class _ArticleCard extends StatelessWidget {
  final EducationArticle article;
  final int availableDp;
  final VoidCallback onUnlock;
  final VoidCallback onRead;

  const _ArticleCard({
    required this.article,
    required this.availableDp,
    required this.onUnlock,
    required this.onRead,
  });

  @override
  Widget build(BuildContext context) {
    final canAfford = availableDp >= article.dpCost;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: article.isUnlocked
              ? AppColors.surfaceLight
              : AppColors.primary.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  article.title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: article.isUnlocked
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                article.isUnlocked ? Icons.lock_open : Icons.lock_outline,
                color: article.isUnlocked
                    ? AppColors.success
                    : AppColors.textSecondary,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (article.isUnlocked)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onRead,
                child: const Text('Read'),
              ),
            )
          else ...[
            if (!canAfford)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'You need ${article.dpCost - availableDp} more DP',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.error),
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: canAfford ? onUnlock : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: canAfford
                      ? AppColors.primary
                      : AppColors.surfaceLight,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.bolt, size: 16),
                    const SizedBox(width: 6),
                    Text('Unlock for ${article.dpCost} DP'),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

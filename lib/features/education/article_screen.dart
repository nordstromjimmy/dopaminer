import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/education_article.dart';

class ArticleScreen extends StatelessWidget {
  final EducationArticle article;

  const ArticleScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    final paragraphs = article.content
        .trim()
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                article.title,
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Free Article',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 32),
              ...paragraphs.map((paragraph) {
                // Render bold headers
                if (paragraph.startsWith('**') && paragraph.endsWith('**')) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12, top: 8),
                    child: Text(
                      paragraph.replaceAll('**', ''),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    paragraph,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.6,
                      color: AppColors.textPrimary,
                    ),
                  ),
                );
              }),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

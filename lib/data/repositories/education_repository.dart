import 'package:hive_flutter/hive_flutter.dart';
import '../models/education_article.dart';
import '../../core/constants/education_constants.dart';
import '../../services/storage/hive_service.dart';

class EducationRepository {
  Box<EducationArticle> get _box =>
      Hive.box<EducationArticle>(HiveService.educationBoxName);

  // Call once on app start to seed articles if box is empty
  Future<void> seedIfEmpty() async {
    if (_box.isNotEmpty) return;
    for (final article in EducationConstants.seedArticles) {
      await _box.add(article);
    }
  }

  List<EducationArticle> getAllArticles() {
    final articles = _box.values.toList();
    articles.sort((a, b) => a.order.compareTo(b.order));
    return articles;
  }

  Future<void> unlockArticle(EducationArticle article) async {
    article.isUnlocked = true;
    await article.save();
  }
}

import 'package:hive_flutter/hive_flutter.dart';

part 'education_article.g.dart';

@HiveType(typeId: 2)
class EducationArticle extends HiveObject {
  @HiveField(0)
  final String title;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final int dpCost;

  @HiveField(3)
  bool isUnlocked;

  @HiveField(4)
  final int order; // Controls reading progression order

  EducationArticle({
    required this.title,
    required this.content,
    required this.dpCost,
    this.isUnlocked = false,
    required this.order,
  });
}

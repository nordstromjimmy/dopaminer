import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/activity_log.dart';
import '../../data/models/user_profile.dart';
import '../../data/models/education_article.dart';

class HiveService {
  static const String activityBoxName = 'activities';
  static const String userBoxName = 'user';
  static const String educationBoxName = 'education';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(ActivityLogAdapter());
    Hive.registerAdapter(UserProfileAdapter());
    Hive.registerAdapter(EducationArticleAdapter());

    // Open boxes
    await Hive.openBox<ActivityLog>(activityBoxName);
    await Hive.openBox<UserProfile>(userBoxName);
    await Hive.openBox<EducationArticle>(educationBoxName);
  }
}

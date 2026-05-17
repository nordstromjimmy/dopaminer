import 'package:dopaminer/data/models/education_article.dart';
import 'package:dopaminer/data/repositories/education_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/activity_log.dart';
import '../data/repositories/activity_repository.dart';
import '../data/repositories/user_repository.dart';
import '../services/ai/claude_service.dart';

// Services
final claudeServiceProvider = Provider((ref) => ClaudeService());
final activityRepositoryProvider = Provider((ref) => ActivityRepository());
final userRepositoryProvider = Provider((ref) => UserRepository());
final educationRepositoryProvider = Provider((ref) => EducationRepository());

// Activity list — notifier so we can refresh after logging
final activitiesProvider =
    NotifierProvider<ActivitiesNotifier, List<ActivityLog>>(
      ActivitiesNotifier.new,
    );

class ActivitiesNotifier extends Notifier<List<ActivityLog>> {
  @override
  List<ActivityLog> build() {
    return ref.read(activityRepositoryProvider).getAllActivities();
  }

  void refresh() {
    state = ref.read(activityRepositoryProvider).getAllActivities();
  }
}

// User profile notifier
final userProfileProvider =
    NotifierProvider<UserProfileNotifier, ({int totalDp, int availableDp})>(
      UserProfileNotifier.new,
    );

class UserProfileNotifier extends Notifier<({int totalDp, int availableDp})> {
  @override
  ({int totalDp, int availableDp}) build() {
    final profile = ref.read(userRepositoryProvider).getProfile();
    return (totalDp: profile.totalDpEarned, availableDp: profile.availableDp);
  }

  void refresh() {
    final profile = ref.read(userRepositoryProvider).getProfile();
    state = (totalDp: profile.totalDpEarned, availableDp: profile.availableDp);
  }
}

final educationProvider =
    NotifierProvider<EducationNotifier, List<EducationArticle>>(
      EducationNotifier.new,
    );

class EducationNotifier extends Notifier<List<EducationArticle>> {
  @override
  List<EducationArticle> build() {
    return ref.read(educationRepositoryProvider).getAllArticles();
  }

  void refresh() {
    state = ref.read(educationRepositoryProvider).getAllArticles();
  }
}

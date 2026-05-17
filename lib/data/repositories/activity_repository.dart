import 'package:hive_flutter/hive_flutter.dart';
import '../models/activity_log.dart';
import '../../services/storage/hive_service.dart';

class ActivityRepository {
  Box<ActivityLog> get _box =>
      Hive.box<ActivityLog>(HiveService.activityBoxName);

  Future<void> saveActivity(ActivityLog log) async {
    await _box.add(log);
  }

  List<ActivityLog> getAllActivities() {
    final activities = _box.values.toList();
    activities.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return activities;
  }
}

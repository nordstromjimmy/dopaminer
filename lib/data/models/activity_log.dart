import 'package:hive_flutter/hive_flutter.dart';

part 'activity_log.g.dart';

@HiveType(typeId: 0)
class ActivityLog extends HiveObject {
  @HiveField(0)
  final String description;

  @HiveField(1)
  final int feelingScore; // 1-10

  @HiveField(2)
  final int dpEarned;

  @HiveField(3)
  final String aiResponse; // The one-liner from Claude

  @HiveField(4)
  final DateTime timestamp;

  ActivityLog({
    required this.description,
    required this.feelingScore,
    required this.dpEarned,
    required this.aiResponse,
    required this.timestamp,
  });
}

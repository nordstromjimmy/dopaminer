import 'package:hive_flutter/hive_flutter.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 1)
class UserProfile extends HiveObject {
  @HiveField(0)
  int totalDpEarned; // Determines level (never decreases)

  @HiveField(1)
  int availableDp; // Spendable balance

  UserProfile({this.totalDpEarned = 0, this.availableDp = 0});
}

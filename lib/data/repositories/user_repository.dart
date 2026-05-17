import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile.dart';
import '../../services/storage/hive_service.dart';

class UserRepository {
  Box<UserProfile> get _box => Hive.box<UserProfile>(HiveService.userBoxName);

  UserProfile getProfile() {
    if (_box.isEmpty) {
      final profile = UserProfile();
      _box.add(profile);
      return profile;
    }
    return _box.values.first;
  }

  Future<void> addDp(int amount) async {
    final profile = getProfile();
    profile.totalDpEarned += amount;
    profile.availableDp += amount;
    await profile.save();
  }

  Future<void> spendDp(int amount) async {
    final profile = getProfile();
    if (profile.availableDp < amount) throw Exception('Not enough DP');
    profile.availableDp -= amount;
    await profile.save();
  }
}

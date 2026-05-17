class LevelConstants {
  // Total DP required to reach each level (index = level number)
  static const List<int> thresholds = [
    0, // Level 1
    500, // Level 2
    1200, // Level 3
    2500, // Level 4
    5000, // Level 5
    9000, // Level 6
    15000, // Level 7
    24000, // Level 8
    37000, // Level 9
    55000, // Level 10
  ];

  static int getLevelFromTotalDp(int totalDp) {
    int level = 1;
    for (int i = 0; i < thresholds.length; i++) {
      if (totalDp >= thresholds[i]) {
        level = i + 1;
      } else {
        break;
      }
    }
    return level;
  }

  static int getDpForLevel(int level) {
    final index = level - 1;
    if (index < 0) return 0;
    if (index >= thresholds.length) return thresholds.last;
    return thresholds[index];
  }

  static int getDpForNextLevel(int level) {
    final index = level; // next level index
    if (index >= thresholds.length) return thresholds.last; // max level
    return thresholds[index];
  }

  static bool isMaxLevel(int level) => level >= thresholds.length;

  // Progress (0.0 - 1.0) within the current level
  static double getLevelProgress(int totalDp) {
    final level = getLevelFromTotalDp(totalDp);
    if (isMaxLevel(level)) return 1.0;

    final currentLevelDp = getDpForLevel(level);
    final nextLevelDp = getDpForNextLevel(level);
    final range = nextLevelDp - currentLevelDp;
    final progress = totalDp - currentLevelDp;

    return (progress / range).clamp(0.0, 1.0);
  }
}

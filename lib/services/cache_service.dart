import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import '../models/profile.dart';
import '../models/stats.dart';
import '../models/streak.dart';

class CacheService {
  // Save username
  Future<void> saveUsername(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUsername, username);
    await prefs.setBool(AppConstants.keyIsLoggedIn, true);
  }

  // Get username
  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyUsername);
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  // Save user profile
  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.keyCachedProfile,
      jsonEncode(profile.toJson()),
    );
  }

  // Get cached profile
  Future<UserProfile?> getCachedProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profileJson = prefs.getString(AppConstants.keyCachedProfile);
      
      if (profileJson != null) {
        return UserProfile.fromJson(jsonDecode(profileJson));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Save stats
  Future<void> saveStats(ProblemStats stats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.keyCachedStats,
      jsonEncode(stats.toJson()),
    );
  }

  // Get cached stats
  Future<ProblemStats?> getCachedStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final statsJson = prefs.getString(AppConstants.keyCachedStats);
      
      if (statsJson != null) {
        return ProblemStats.fromJson(jsonDecode(statsJson));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Save streak
  Future<void> saveStreak(StreakData streak) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.keyCachedStreak,
      jsonEncode(streak.toJson()),
    );
  }

  // Get cached streak
  Future<StreakData?> getCachedStreak() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final streakJson = prefs.getString(AppConstants.keyCachedStreak);
      
      if (streakJson != null) {
        final data = jsonDecode(streakJson);
        return StreakData(
          currentStreak: data['currentStreak'] ?? 0,
          longestStreak: data['longestStreak'] ?? 0,
          isTodayCompleted: data['isTodayCompleted'] ?? false,
          lastCompletedDate: data['lastCompletedDate'] != null
              ? DateTime.parse(data['lastCompletedDate'])
              : null,
          completedDates: List<String>.from(data['completedDates'] ?? []),
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Save all user data at once
  Future<void> saveUserData({
    required UserProfile profile,
    required ProblemStats stats,
    required StreakData streak,
  }) async {
    await Future.wait([
      saveProfile(profile),
      saveStats(stats),
      saveStreak(streak),
      saveLastFetchTime(),
    ]);
  }

  // Get all cached user data
  Future<Map<String, dynamic>?> getCachedUserData() async {
    try {
      final profile = await getCachedProfile();
      final stats = await getCachedStats();
      final streak = await getCachedStreak();

      if (profile != null && stats != null && streak != null) {
        return {
          'profile': profile,
          'stats': stats,
          'streak': streak,
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Save last fetch time
  Future<void> saveLastFetchTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.keyLastFetchTime,
      DateTime.now().toIso8601String(),
    );
  }

  // Get last fetch time
  Future<DateTime?> getLastFetchTime() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timeString = prefs.getString(AppConstants.keyLastFetchTime);
      
      if (timeString != null) {
        return DateTime.parse(timeString);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Check if cache is valid
  Future<bool> isCacheValid() async {
    final lastFetchTime = await getLastFetchTime();
    
    if (lastFetchTime == null) {
      return false;
    }

    final now = DateTime.now();
    final difference = now.difference(lastFetchTime);
    
    return difference < AppConstants.cacheValidDuration;
  }

  // Logout - clear all data
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Clear only cached data (keep username)
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyCachedProfile);
    await prefs.remove(AppConstants.keyCachedStats);
    await prefs.remove(AppConstants.keyCachedStreak);
    await prefs.remove(AppConstants.keyLastFetchTime);
    await prefs.remove(AppConstants.keyTodayCompleted);
    await prefs.remove(AppConstants.keyLocalStreak);
    await prefs.remove(AppConstants.keyLastSubmissionCheck);
  }

  // Generic save string data
  Future<void> saveData(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  // Generic get string data
  Future<String?> getData(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  // Save boolean data
  Future<void> saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  // Get boolean data
  Future<bool?> getBool(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

  // Save integer data
  Future<void> saveInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  // Get integer data
  Future<int?> getInt(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key);
  }
}

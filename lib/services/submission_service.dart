import 'dart:convert';
import '../models/submission.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../utils/constants.dart';

class SubmissionService {
  final ApiService _apiService = ApiService();
  final CacheService _cacheService = CacheService();

  /// Check if user has solved any problem today (UTC)
  Future<TodayStatus> checkTodayCompletion(String username) async {
    try {
      // Fetch recent submissions
      final submissionsData = await _apiService.getRecentSubmissions(username, limit: 100);
      
      // Convert to Submission objects
      final submissions = submissionsData
          .map((json) => Submission.fromJson(json))
          .toList();
      
      // Get today's date in UTC
      final now = DateTime.now().toUtc();
      final today = DateTime(now.year, now.month, now.day);
      final todayString = today.toIso8601String().split('T')[0];
      
      // Check if any submission is from today
      final todaySubmissions = submissions.where((submission) {
        final submissionDate = submission.submissionDate;
        final submissionDay = DateTime(
          submissionDate.year,
          submissionDate.month,
          submissionDate.day,
        );
        return submissionDay.isAtSameMomentAs(today);
      }).toList();
      
      final isTodayCompleted = todaySubmissions.isNotEmpty;
      
      // Get unique submission dates (UTC days)
      final uniqueDates = <String>{};
      for (var submission in submissions) {
        uniqueDates.add(submission.submissionDateString);
      }
      
      final sortedDates = uniqueDates.toList()..sort((a, b) => b.compareTo(a));
      
      // Calculate local streak
      final localStreak = _calculateLocalStreak(sortedDates, todayString);
      
      // Create status object
      final status = TodayStatus(
        isCompleted: isTodayCompleted,
        localStreak: localStreak,
        lastChecked: DateTime.now().toUtc(),
        recentDates: sortedDates.take(30).toList(),
      );
      
      // Cache the status
      await _cacheStatus(status);
      
      return status;
    } catch (e) {
      // If error, return cached status
      return await getCachedStatus();
    }
  }

  /// Calculate local streak from sorted dates (descending)
  int _calculateLocalStreak(List<String> sortedDates, String todayString) {
    if (sortedDates.isEmpty) return 0;
    
    int streak = 0;
    final now = DateTime.now().toUtc();
    final today = DateTime(now.year, now.month, now.day);
    
    // Start checking from today or yesterday
    DateTime checkDate = today;
    
    // If today is not in the list, start from yesterday
    if (!sortedDates.contains(todayString)) {
      checkDate = today.subtract(const Duration(days: 1));
    }
    
    // Count consecutive days backwards
    while (true) {
      final checkDateString = checkDate.toIso8601String().split('T')[0];
      
      if (sortedDates.contains(checkDateString)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
      
      // Safety: don't check more than 366 days
      if (streak > 366) break;
    }
    
    return streak;
  }

  /// Cache the today status
  Future<void> _cacheStatus(TodayStatus status) async {
    try {
      await _cacheService.saveData(
        AppConstants.keyTodayCompleted,
        status.isCompleted.toString(),
      );
      await _cacheService.saveData(
        AppConstants.keyLocalStreak,
        status.localStreak.toString(),
      );
      await _cacheService.saveData(
        AppConstants.keyLastSubmissionCheck,
        jsonEncode(status.toJson()),
      );
    } catch (e) {
      // Ignore cache errors
    }
  }

  /// Get cached status (for offline mode)
  Future<TodayStatus> getCachedStatus() async {
    try {
      final cachedJson = await _cacheService.getData(AppConstants.keyLastSubmissionCheck);
      
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final json = jsonDecode(cachedJson);
        return TodayStatus.fromJson(json);
      }
    } catch (e) {
      // Ignore parsing errors
    }
    
    // Return default status
    return TodayStatus(
      isCompleted: false,
      localStreak: 0,
      lastChecked: DateTime.now().toUtc(),
      recentDates: [],
    );
  }

  /// Check if cached status is from today
  Future<bool> isCacheStillValid() async {
    try {
      final status = await getCachedStatus();
      final now = DateTime.now().toUtc();
      final today = DateTime(now.year, now.month, now.day);
      final cachedDay = DateTime(
        status.lastChecked.year,
        status.lastChecked.month,
        status.lastChecked.day,
      );
      
      return cachedDay.isAtSameMomentAs(today);
    } catch (e) {
      return false;
    }
  }

  /// Get today status (cached if valid, otherwise fetch fresh)
  Future<TodayStatus> getTodayStatus(String username, {bool forceRefresh = false}) async {
    // Check if we need to refresh
    if (!forceRefresh) {
      final isValid = await isCacheStillValid();
      if (isValid) {
        return await getCachedStatus();
      }
    }
    
    // Fetch fresh data
    return await checkTodayCompletion(username);
  }
}

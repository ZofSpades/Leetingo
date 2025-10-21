import 'package:home_widget/home_widget.dart';
import '../services/cache_service.dart';
import '../services/api_service.dart';
import '../services/submission_service.dart';

class WidgetService {
  static final WidgetService _instance = WidgetService._internal();
  factory WidgetService() => _instance;
  WidgetService._internal();

  final CacheService _cacheService = CacheService();
  final ApiService _apiService = ApiService();
  final SubmissionService _submissionService = SubmissionService();

  // Initialize widget
  Future<void> initialize() async {
    await HomeWidget.setAppGroupId('group.com.leetingo');
  }

  // Update widget with current data
  Future<void> updateWidget() async {
    try {
      // Get username
      final username = await _cacheService.getUsername();
      if (username == null) return;

      // Try to get fresh data, fallback to cache
      var streak = await _cacheService.getCachedStreak();
      var stats = await _cacheService.getCachedStats();
      var profile = await _cacheService.getCachedProfile();
      var todayStatus = await _submissionService.getCachedStatus();

      // Try to fetch fresh data
      try {
        await _apiService.getUserData(username);
        
        // Also check today's completion
        todayStatus = await _submissionService.getTodayStatus(username, forceRefresh: false);
        
        // Refresh cached data after fetch
        streak = await _cacheService.getCachedStreak();
        stats = await _cacheService.getCachedStats();
        profile = await _cacheService.getCachedProfile();
      } catch (e) {
        // Use cached data if fetch fails
        print('Failed to fetch fresh data for widget: $e');
      }

      if (streak != null && stats != null) {
        // Use LeetCode's official streak and real-time today completion
        final displayStreak = streak.currentStreak;
        final isCompleted = todayStatus.isCompleted;
        
        // Save data to widget
        await HomeWidget.saveWidgetData<int>('streak', displayStreak);
        await HomeWidget.saveWidgetData<bool>('isCompleted', isCompleted);
        await HomeWidget.saveWidgetData<int>('totalSolved', stats.totalSolved);
        await HomeWidget.saveWidgetData<int>('ranking', profile?.ranking ?? 0);
        await HomeWidget.saveWidgetData<String>('username', username);

        // Update widget
        await HomeWidget.updateWidget(
          androidName: 'LeetingoWidgetProvider',
        );
      }
    } catch (e) {
      print('Error updating widget: $e');
    }
  }

  // Register background update callback
  Future<void> registerBackgroundCallback() async {
    await HomeWidget.registerInteractivityCallback(backgroundCallback);
  }
}

// Background callback for widget updates
@pragma('vm:entry-point')
void backgroundCallback(Uri? uri) async {
  if (uri?.host == 'refresh') {
    await WidgetService().updateWidget();
  }
}

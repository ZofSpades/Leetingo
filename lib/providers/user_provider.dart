import 'package:flutter/foundation.dart';
import '../models/profile.dart';
import '../models/stats.dart';
import '../models/streak.dart';
import '../models/submission.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../services/submission_service.dart';

class UserProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final CacheService _cacheService = CacheService();
  final SubmissionService _submissionService = SubmissionService();

  // User data
  UserProfile? _profile;
  ProblemStats? _stats;
  StreakData? _streak;
  String? _username;
  TodayStatus? _todayStatus;

  // State management
  bool _isLoading = false;
  bool _isOffline = false;
  String? _errorMessage;
  DateTime? _lastFetchTime;

  // Getters
  UserProfile? get profile => _profile;
  ProblemStats? get stats => _stats;
  StreakData? get streak => _streak;
  String? get username => _username;
  TodayStatus? get todayStatus => _todayStatus;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get errorMessage => _errorMessage;
  DateTime? get lastFetchTime => _lastFetchTime;
  bool get hasData => _profile != null && _stats != null && _streak != null;
  bool get isTodayCompleted => _todayStatus?.isCompleted ?? false;
  int get localStreak => _todayStatus?.localStreak ?? _streak?.currentStreak ?? 0;

  // Initialize - load cached data and fetch fresh data
  Future<void> initialize() async {
    try {
      _username = await _cacheService.getUsername();
      
      if (_username != null) {
        // Load cached data first
        await loadCachedData();
        
        // Load cached today status
        _todayStatus = await _submissionService.getCachedStatus();
        
        // Then try to fetch fresh data
        await fetchUserData(forceRefresh: false);
        
        // Check today's completion
        await checkTodayCompletion(forceRefresh: false);
      }
    } catch (e) {
      _errorMessage = 'Failed to initialize: $e';
      notifyListeners();
    }
  }

  // Load cached data
  Future<void> loadCachedData() async {
    try {
      final cachedData = await _cacheService.getCachedUserData();
      
      if (cachedData != null) {
        _profile = cachedData['profile'];
        _stats = cachedData['stats'];
        _streak = cachedData['streak'];
        _lastFetchTime = await _cacheService.getLastFetchTime();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading cached data: $e');
    }
  }

  // Fetch user data from API
  Future<void> fetchUserData({bool forceRefresh = false}) async {
    if (_username == null) return;

    // Check if cache is valid and we're not forcing refresh
    if (!forceRefresh && await _cacheService.isCacheValid()) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    _isOffline = false;
    notifyListeners();

    try {
      // Fetch data from API
      final userData = await _apiService.getUserData(_username!);

      // Parse the data
      _profile = UserProfile.fromJson(userData['profile']);
      _stats = ProblemStats.fromJson({'matchedUser': {'submitStatsGlobal': {'acSubmissionNum': _convertStatsToList(userData['stats'])}}});
      _streak = StreakData(
        currentStreak: userData['streak']['currentStreak'] ?? 0,
        longestStreak: userData['streak']['longestStreak'] ?? 0,
        isTodayCompleted: userData['streak']['isTodayCompleted'] ?? false,
        lastCompletedDate: userData['streak']['lastCompletedDate'] != null
            ? DateTime.parse(userData['streak']['lastCompletedDate'])
            : null,
        completedDates: List<String>.from(userData['streak']['completedDates'] ?? []),
      );

      // Save to cache
      await _cacheService.saveUserData(
        profile: _profile!,
        stats: _stats!,
        streak: _streak!,
      );

      _lastFetchTime = DateTime.now();
      _isOffline = false;
      
      // Also check today's completion when fetching user data
      await checkTodayCompletion(forceRefresh: forceRefresh);
    } catch (e) {
      _errorMessage = e.toString();
      _isOffline = true;
      
      // Load cached data as fallback
      if (!hasData) {
        await loadCachedData();
      }
      
      debugPrint('Error fetching user data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Convert stats map to list format for ProblemStats.fromJson
  List<Map<String, dynamic>> _convertStatsToList(Map<String, dynamic> stats) {
    return [
      {'difficulty': 'All', 'count': stats['totalSolved']},
      {'difficulty': 'Easy', 'count': stats['easySolved']},
      {'difficulty': 'Medium', 'count': stats['mediumSolved']},
      {'difficulty': 'Hard', 'count': stats['hardSolved']},
    ];
  }

  // Login with username
  Future<bool> login(String username) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Check if user exists
      final exists = await _apiService.checkUserExists(username);
      
      if (!exists) {
        _errorMessage = 'User not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Save username
      await _cacheService.saveUsername(username);
      _username = username;

      // Fetch user data
      await fetchUserData(forceRefresh: true);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Check today's completion status
  Future<void> checkTodayCompletion({bool forceRefresh = false}) async {
    if (_username == null) return;

    try {
      _todayStatus = await _submissionService.getTodayStatus(
        _username!,
        forceRefresh: forceRefresh,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error checking today completion: $e');
      // Load cached status as fallback
      _todayStatus = await _submissionService.getCachedStatus();
      notifyListeners();
    }
  }

  // Refresh today's status (called after user might have solved a problem)
  Future<void> refreshTodayStatus() async {
    await checkTodayCompletion(forceRefresh: true);
  }

  // Logout
  Future<void> logout() async {
    await _cacheService.logout();
    _profile = null;
    _stats = null;
    _streak = null;
    _username = null;
    _todayStatus = null;
    _errorMessage = null;
    _lastFetchTime = null;
    notifyListeners();
  }

  // Refresh data manually
  Future<void> refresh() async {
    await fetchUserData(forceRefresh: true);
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

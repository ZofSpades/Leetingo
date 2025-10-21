class StreakData {
  final int currentStreak;
  final int longestStreak;
  final bool isTodayCompleted;
  final DateTime? lastCompletedDate;
  final List<String> completedDates; // ISO format dates

  StreakData({
    required this.currentStreak,
    required this.longestStreak,
    required this.isTodayCompleted,
    this.lastCompletedDate,
    this.completedDates = const [],
  });

  factory StreakData.fromJson(Map<String, dynamic> json) {
    // Handle both API structure (nested matchedUser) and cached structure (flat)
    final bool hasNestedStructure = json.containsKey('matchedUser');
    
    if (!hasNestedStructure) {
      // Cached structure - directly return from flat JSON
      return StreakData(
        currentStreak: json['currentStreak'] ?? 0,
        longestStreak: json['longestStreak'] ?? 0,
        isTodayCompleted: json['isTodayCompleted'] ?? false,
        lastCompletedDate: json['lastCompletedDate'] != null 
            ? DateTime.parse(json['lastCompletedDate']) 
            : null,
        completedDates: json['completedDates'] != null 
            ? List<String>.from(json['completedDates']) 
            : [],
      );
    }
    
    // API structure - parse from nested matchedUser
    final streakData = json['matchedUser']?['userCalendar'] ?? {};
    final submissionCalendar = streakData['submissionCalendar'];
    
    // Parse submission calendar (Unix timestamps)
    List<String> completedDates = [];
    int currentStreak = 0;
    bool isTodayCompleted = false;
    
    if (submissionCalendar != null && submissionCalendar is Map) {
      // Convert Unix timestamps to dates
      completedDates = submissionCalendar.keys
          .map((timestamp) {
            try {
              final date = DateTime.fromMillisecondsSinceEpoch(
                int.parse(timestamp) * 1000,
              );
              return date.toIso8601String().split('T')[0];
            } catch (e) {
              return null;
            }
          })
          .where((date) => date != null)
          .cast<String>()
          .toList();
      
      completedDates.sort((a, b) => b.compareTo(a)); // Sort descending
      
      // Check if today is completed
      final today = DateTime.now().toIso8601String().split('T')[0];
      isTodayCompleted = completedDates.contains(today);
      
      // Calculate current streak
      currentStreak = _calculateCurrentStreak(completedDates);
    }

    // Use locally calculated streak from submission calendar
    // The API's streak field can be outdated, so calculate from actual submissions
    final finalCurrentStreak = currentStreak;
    
    // Calculate longest streak from all dates
    final longestStreakValue = _calculateLongestStreak(completedDates);
    
    return StreakData(
      currentStreak: finalCurrentStreak,
      longestStreak: longestStreakValue,
      isTodayCompleted: isTodayCompleted,
      lastCompletedDate: completedDates.isNotEmpty 
          ? DateTime.parse(completedDates.first) 
          : null,
      completedDates: completedDates,
    );
  }

  static int _calculateCurrentStreak(List<String> dates) {
    if (dates.isEmpty) return 0;
    
    int streak = 0;
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    final todayStr = today.toIso8601String().split('T')[0];
    
    // Start from today or yesterday
    DateTime checkDate = dates[0] == todayStr
        ? today
        : today.subtract(const Duration(days: 1));
    
    for (int i = 0; i < dates.length && i < 366; i++) {
      final dateStr = checkDate.toIso8601String().split('T')[0];
      
      if (dates.contains(dateStr)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    
    return streak;
  }

  /// Calculate the longest streak from all dates in the calendar
  static int _calculateLongestStreak(List<String> dates) {
    if (dates.isEmpty) return 0;
    
    // Sort dates in ascending order for easier processing
    final sortedDates = List<String>.from(dates)..sort();
    
    int maxStreak = 1;
    int currentStreakCount = 1;
    
    for (int i = 1; i < sortedDates.length; i++) {
      final prevDate = DateTime.parse(sortedDates[i - 1]);
      final currDate = DateTime.parse(sortedDates[i]);
      
      // Check if dates are consecutive (1 day apart)
      final difference = currDate.difference(prevDate).inDays;
      
      if (difference == 1) {
        currentStreakCount++;
        maxStreak = currentStreakCount > maxStreak ? currentStreakCount : maxStreak;
      } else {
        currentStreakCount = 1;
      }
    }
    
    return maxStreak;
  }

  Map<String, dynamic> toJson() {
    return {
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'isTodayCompleted': isTodayCompleted,
      'lastCompletedDate': lastCompletedDate?.toIso8601String(),
      'completedDates': completedDates,
    };
  }

  StreakData copyWith({
    int? currentStreak,
    int? longestStreak,
    bool? isTodayCompleted,
    DateTime? lastCompletedDate,
    List<String>? completedDates,
  }) {
    return StreakData(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      isTodayCompleted: isTodayCompleted ?? this.isTodayCompleted,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      completedDates: completedDates ?? this.completedDates,
    );
  }
}

class AppConstants {
  // API Configuration
  static const String leetcodeGraphQLUrl = 'https://leetcode.com/graphql';
  static const String leetcodeBaseUrl = 'https://leetcode.com';
  
  // App Configuration
  static const String appName = 'Leetingo';
  static const String appVersion = '1.0.0';
  
  // Storage Keys
  static const String keyUsername = 'username';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyCachedProfile = 'cached_profile';
  static const String keyCachedStats = 'cached_stats';
  static const String keyCachedStreak = 'cached_streak';
  static const String keyLastFetchTime = 'last_fetch_time';
  static const String keyTodayCompleted = 'today_completed';
  static const String keyLocalStreak = 'local_streak';
  static const String keyLastSubmissionCheck = 'last_submission_check';
  
  // Notification Configuration
  static const String notificationChannelId = 'leetingo_daily_reminder';
  static const String notificationChannelName = 'Daily Challenge Reminder';
  static const String notificationChannelDescription = 'Reminds you to complete your daily LeetCode challenge';
  static const int notificationId = 1;
  
  // Default notification time (8 PM)
  static const int defaultNotificationHour = 20;
  static const int defaultNotificationMinute = 0;
  
  // Widget Configuration
  static const String widgetName = 'LeetingoWidget';
  static const String widgetUpdateAction = 'com.leetingo.WIDGET_UPDATE';
  
  // Cache Configuration
  static const Duration cacheValidDuration = Duration(hours: 1);
  static const Duration widgetUpdateInterval = Duration(hours: 3);
  
  // GraphQL Queries
  static const String getUserProfileQuery = '''
    query getUserProfile(\$username: String!) {
      matchedUser(username: \$username) {
        username
        profile {
          realName
          userAvatar
          ranking
          aboutMe
          reputation
        }
        submitStatsGlobal {
          acSubmissionNum {
            difficulty
            count
          }
        }
      }
    }
  ''';
  
  static const String getUserStreakQuery = '''
    query getUserStreak(\$username: String!) {
      matchedUser(username: \$username) {
        userCalendar {
          activeYears
          streak
          totalActiveDays
          submissionCalendar
        }
      }
    }
  ''';
  
  static const String getDailyChallengeQuery = '''
    query questionOfToday {
      activeDailyCodingChallengeQuestion {
        date
        link
        question {
          questionId
          title
          titleSlug
          difficulty
        }
      }
    }
  ''';
  
  static const String getUserDailyChallengeStatusQuery = '''
    query getUserDailyChallengeStatus(\$username: String!, \$titleSlug: String!) {
      matchedUser(username: \$username) {
        submitStatsGlobal {
          acSubmissionNum {
            difficulty
            count
            submissions
          }
        }
      }
      question(titleSlug: \$titleSlug) {
        questionId
        title
        titleSlug
      }
    }
  ''';
  
  static const String getRecentSubmissionsQuery = '''
    query getRecentSubmissions(\$username: String!, \$limit: Int!) {
      recentAcSubmissionList(username: \$username, limit: \$limit) {
        id
        title
        titleSlug
        timestamp
      }
    }
  ''';
  
  // Error Messages
  static const String errorNoInternet = 'No internet connection. Showing cached data.';
  static const String errorUserNotFound = 'User not found. Please check the username.';
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorInvalidUsername = 'Please enter a valid username.';
  
  // Success Messages
  static const String successLoginMessage = 'Welcome back!';
  static const String successRefreshMessage = 'Data refreshed successfully!';
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;
  static const double cardElevation = 2.0;
  
  // Animation Durations
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration splashScreenDuration = Duration(seconds: 2);
}

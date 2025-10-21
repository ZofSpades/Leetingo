import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../models/profile.dart';
import '../models/stats.dart';
import '../models/streak.dart';

class ApiService {
  final String baseUrl = AppConstants.leetcodeGraphQLUrl;
  
  // Fetch user profile and stats
  Future<Map<String, dynamic>> getUserProfile(String username) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Referer': 'https://leetcode.com',
        },
        body: jsonEncode({
          'query': AppConstants.getUserProfileQuery,
          'variables': {'username': username},
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['errors'] != null) {
          throw Exception(AppConstants.errorUserNotFound);
        }
        
        return data['data'];
      } else {
        throw Exception('Failed to fetch user profile: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching user profile: $e');
    }
  }

  // Fetch user streak data
  Future<Map<String, dynamic>> getUserStreak(String username) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Referer': 'https://leetcode.com',
        },
        body: jsonEncode({
          'query': AppConstants.getUserStreakQuery,
          'variables': {'username': username},
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['errors'] != null) {
          throw Exception(AppConstants.errorUserNotFound);
        }
        
        return data['data'];
      } else {
        throw Exception('Failed to fetch user streak: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching user streak: $e');
    }
  }

  // Fetch daily challenge
  Future<Map<String, dynamic>> getDailyChallenge() async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Referer': 'https://leetcode.com',
        },
        body: jsonEncode({
          'query': AppConstants.getDailyChallengeQuery,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['errors'] != null) {
          throw Exception('Failed to fetch daily challenge');
        }
        
        return data['data'];
      } else {
        throw Exception('Failed to fetch daily challenge: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching daily challenge: $e');
    }
  }

  // Fetch all user data in one go
  Future<Map<String, dynamic>> getUserData(String username) async {
    try {
      // Fetch profile and streak in parallel
      final results = await Future.wait([
        getUserProfile(username),
        getUserStreak(username),
      ]);

      final profileData = results[0];
      final streakData = results[1];

      // Parse the data
      final profile = UserProfile.fromJson(profileData['matchedUser'] ?? {});
      final stats = ProblemStats.fromJson(profileData);
      final streak = StreakData.fromJson(streakData);

      return {
        'profile': profile.toJson(),
        'stats': stats.toJson(),
        'streak': streak.toJson(),
        'lastFetchTime': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      throw Exception('Error fetching user data: $e');
    }
  }

  // Check if user exists
  Future<bool> checkUserExists(String username) async {
    try {
      final data = await getUserProfile(username);
      return data['matchedUser'] != null;
    } catch (e) {
      return false;
    }
  }

  // Get user's submission calendar to check today's status
  Future<bool> isTodayCompleted(String username) async {
    try {
      final streakData = await getUserStreak(username);
      final streak = StreakData.fromJson(streakData);
      return streak.isTodayCompleted;
    } catch (e) {
      return false;
    }
  }

  // Fetch recent accepted submissions (last 30 days)
  Future<List<Map<String, dynamic>>> getRecentSubmissions(String username, {int limit = 100}) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Referer': 'https://leetcode.com',
        },
        body: jsonEncode({
          'query': AppConstants.getRecentSubmissionsQuery,
          'variables': {
            'username': username,
            'limit': limit,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['errors'] != null) {
          throw Exception('Failed to fetch submissions');
        }
        
        final submissions = data['data']?['recentAcSubmissionList'] as List?;
        if (submissions == null) return [];
        
        return submissions.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to fetch submissions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching submissions: $e');
    }
  }
}

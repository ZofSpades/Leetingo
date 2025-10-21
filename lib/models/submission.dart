class Submission {
  final String id;
  final String title;
  final String titleSlug;
  final int timestamp; // Unix timestamp in seconds

  Submission({
    required this.id,
    required this.title,
    required this.titleSlug,
    required this.timestamp,
  });

  factory Submission.fromJson(Map<String, dynamic> json) {
    return Submission(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      titleSlug: json['titleSlug'] ?? '',
      timestamp: int.tryParse(json['timestamp']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'titleSlug': titleSlug,
      'timestamp': timestamp,
    };
  }

  DateTime get submissionDate {
    return DateTime.fromMillisecondsSinceEpoch(timestamp * 1000, isUtc: true);
  }

  String get submissionDateString {
    return submissionDate.toIso8601String().split('T')[0];
  }
}

class TodayStatus {
  final bool isCompleted;
  final int localStreak;
  final DateTime lastChecked;
  final List<String> recentDates; // Last 30 days with submissions

  TodayStatus({
    required this.isCompleted,
    required this.localStreak,
    required this.lastChecked,
    this.recentDates = const [],
  });

  factory TodayStatus.fromJson(Map<String, dynamic> json) {
    return TodayStatus(
      isCompleted: json['isCompleted'] ?? false,
      localStreak: json['localStreak'] ?? 0,
      lastChecked: json['lastChecked'] != null
          ? DateTime.parse(json['lastChecked'])
          : DateTime.now(),
      recentDates: json['recentDates'] != null
          ? List<String>.from(json['recentDates'])
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isCompleted': isCompleted,
      'localStreak': localStreak,
      'lastChecked': lastChecked.toIso8601String(),
      'recentDates': recentDates,
    };
  }

  TodayStatus copyWith({
    bool? isCompleted,
    int? localStreak,
    DateTime? lastChecked,
    List<String>? recentDates,
  }) {
    return TodayStatus(
      isCompleted: isCompleted ?? this.isCompleted,
      localStreak: localStreak ?? this.localStreak,
      lastChecked: lastChecked ?? this.lastChecked,
      recentDates: recentDates ?? this.recentDates,
    );
  }
}

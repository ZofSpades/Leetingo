class ProblemStats {
  final int totalSolved;
  final int easySolved;
  final int mediumSolved;
  final int hardSolved;
  final int totalQuestions;
  final int easyTotal;
  final int mediumTotal;
  final int hardTotal;
  final double acceptanceRate;

  ProblemStats({
    required this.totalSolved,
    required this.easySolved,
    required this.mediumSolved,
    required this.hardSolved,
    required this.totalQuestions,
    required this.easyTotal,
    required this.mediumTotal,
    required this.hardTotal,
    this.acceptanceRate = 0.0,
  });

  factory ProblemStats.fromJson(Map<String, dynamic> json) {
    final allQuestions = json['matchedUser']?['submitStatsGlobal']?['acSubmissionNum'] ?? [];
    
    int totalSolved = 0;
    int easySolved = 0;
    int mediumSolved = 0;
    int hardSolved = 0;

    for (var item in allQuestions) {
      if (item['difficulty'] == 'All') {
        totalSolved = item['count'] ?? 0;
      } else if (item['difficulty'] == 'Easy') {
        easySolved = item['count'] ?? 0;
      } else if (item['difficulty'] == 'Medium') {
        mediumSolved = item['count'] ?? 0;
      } else if (item['difficulty'] == 'Hard') {
        hardSolved = item['count'] ?? 0;
      }
    }

    return ProblemStats(
      totalSolved: totalSolved,
      easySolved: easySolved,
      mediumSolved: mediumSolved,
      hardSolved: hardSolved,
      totalQuestions: 3000, // Approximate total
      easyTotal: 700,
      mediumTotal: 1500,
      hardTotal: 800,
      acceptanceRate: 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalSolved': totalSolved,
      'easySolved': easySolved,
      'mediumSolved': mediumSolved,
      'hardSolved': hardSolved,
      'totalQuestions': totalQuestions,
      'easyTotal': easyTotal,
      'mediumTotal': mediumTotal,
      'hardTotal': hardTotal,
      'acceptanceRate': acceptanceRate,
    };
  }

  double get easyProgress => easyTotal > 0 ? easySolved / easyTotal : 0.0;
  double get mediumProgress => mediumTotal > 0 ? mediumSolved / mediumTotal : 0.0;
  double get hardProgress => hardTotal > 0 ? hardSolved / hardTotal : 0.0;
  double get overallProgress => totalQuestions > 0 ? totalSolved / totalQuestions : 0.0;

  ProblemStats copyWith({
    int? totalSolved,
    int? easySolved,
    int? mediumSolved,
    int? hardSolved,
    int? totalQuestions,
    int? easyTotal,
    int? mediumTotal,
    int? hardTotal,
    double? acceptanceRate,
  }) {
    return ProblemStats(
      totalSolved: totalSolved ?? this.totalSolved,
      easySolved: easySolved ?? this.easySolved,
      mediumSolved: mediumSolved ?? this.mediumSolved,
      hardSolved: hardSolved ?? this.hardSolved,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      easyTotal: easyTotal ?? this.easyTotal,
      mediumTotal: mediumTotal ?? this.mediumTotal,
      hardTotal: hardTotal ?? this.hardTotal,
      acceptanceRate: acceptanceRate ?? this.acceptanceRate,
    );
  }
}

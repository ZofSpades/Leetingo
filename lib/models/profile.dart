class UserProfile {
  final String username;
  final String? realName;
  final String? avatar;
  final int ranking;
  final String? aboutMe;
  final int reputation;
  final int contributionPoints;

  UserProfile({
    required this.username,
    this.realName,
    this.avatar,
    required this.ranking,
    this.aboutMe,
    required this.reputation,
    required this.contributionPoints,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    // Handle both API structure (nested profile) and cached structure (flat)
    final bool hasNestedProfile = json.containsKey('profile');
    final profile = hasNestedProfile ? (json['profile'] ?? {}) : json;
    
    final ranking = hasNestedProfile 
        ? (profile['ranking'] ?? 0)
        : (json['ranking'] ?? 0);
    
    return UserProfile(
      username: json['username'] ?? '',
      realName: hasNestedProfile ? profile['realName'] : json['realName'],
      avatar: hasNestedProfile ? profile['userAvatar'] : json['avatar'],
      ranking: ranking,
      aboutMe: hasNestedProfile ? profile['aboutMe'] : json['aboutMe'],
      reputation: hasNestedProfile ? (profile['reputation'] ?? 0) : (json['reputation'] ?? 0),
      contributionPoints: json['contributions']?['points'] ?? json['contributionPoints'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'realName': realName,
      'avatar': avatar,
      'ranking': ranking,
      'aboutMe': aboutMe,
      'reputation': reputation,
      'contributionPoints': contributionPoints,
    };
  }

  UserProfile copyWith({
    String? username,
    String? realName,
    String? avatar,
    int? ranking,
    String? aboutMe,
    int? reputation,
    int? contributionPoints,
  }) {
    return UserProfile(
      username: username ?? this.username,
      realName: realName ?? this.realName,
      avatar: avatar ?? this.avatar,
      ranking: ranking ?? this.ranking,
      aboutMe: aboutMe ?? this.aboutMe,
      reputation: reputation ?? this.reputation,
      contributionPoints: contributionPoints ?? this.contributionPoints,
    );
  }
}

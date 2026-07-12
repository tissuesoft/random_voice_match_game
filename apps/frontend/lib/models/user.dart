class User {
  final String id;
  final String? email;
  final String nickname;
  final int? age;
  final String? gender;
  final String? country;
  final String? language;
  final bool profileCompleted;
  final String provider;
  final List<String> favoriteGameIds;

  const User({
    required this.id,
    this.email,
    required this.nickname,
    this.age,
    this.gender,
    this.country,
    this.language,
    required this.profileCompleted,
    required this.provider,
    this.favoriteGameIds = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String?,
      nickname: (json['nickname'] as String?) ?? 'Player',
      age: json['age'] as int?,
      gender: json['gender'] as String?,
      country: json['country'] as String?,
      language: json['language'] as String?,
      profileCompleted: json['profileCompleted'] as bool? ?? false,
      provider: json['provider'] as String? ?? 'local',
      favoriteGameIds: (json['favoriteGameIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  User copyWith({
    String? nickname,
    int? age,
    String? gender,
    String? country,
    String? language,
    bool? profileCompleted,
    List<String>? favoriteGameIds,
  }) {
    return User(
      id: id,
      email: email,
      nickname: nickname ?? this.nickname,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      country: country ?? this.country,
      language: language ?? this.language,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      provider: provider,
      favoriteGameIds: favoriteGameIds ?? this.favoriteGameIds,
    );
  }
}

class AuthResponse {
  final String accessToken;
  final User user;

  const AuthResponse({required this.accessToken, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] as String,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

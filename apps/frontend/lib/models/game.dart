class Game {
  final String id;
  final String slug;
  final String name;
  final String? nameKo;
  final String? iconKey;
  final int sortOrder;

  const Game({
    required this.id,
    required this.slug,
    required this.name,
    this.nameKo,
    this.iconKey,
    this.sortOrder = 0,
  });

  String get displayName => nameKo ?? name;

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      nameKo: json['nameKo'] as String?,
      iconKey: json['iconKey'] as String?,
      sortOrder: json['sortOrder'] as int? ?? 0,
    );
  }
}

class PlayStyle {
  final String tag;
  final String labelKo;

  const PlayStyle({required this.tag, required this.labelKo});

  factory PlayStyle.fromJson(Map<String, dynamic> json) {
    return PlayStyle(
      tag: json['tag'] as String,
      labelKo: json['labelKo'] as String,
    );
  }
}

class RecentMatch {
  final String id;
  final String gameId;
  final String? matchRoomId;
  final String? partnerId;
  final DateTime? createdAt;

  const RecentMatch({
    required this.id,
    required this.gameId,
    this.matchRoomId,
    this.partnerId,
    this.createdAt,
  });

  factory RecentMatch.fromJson(Map<String, dynamic> json) {
    return RecentMatch(
      id: json['id'] as String,
      gameId: json['gameId'] as String,
      matchRoomId: json['matchRoomId'] as String?,
      partnerId: json['partnerId'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}

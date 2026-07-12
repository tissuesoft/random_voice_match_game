class Participant {
  final String id;
  final String? nickname;

  const Participant({required this.id, this.nickname});

  String get displayName => nickname ?? id.substring(0, 8);

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      id: json['id'] as String,
      nickname: json['nickname'] as String?,
    );
  }
}

typedef MatchPhase =
    String; // queued | searching | matched | joined | left | cancelled | idle

class MatchStatusEvent {
  final String userId;
  final MatchPhase status;
  final String? queueId;
  final int? waitingCount;
  final int? estimatedSeconds;
  final String? matchRoomId;
  final String? voiceRoomId;
  final String? livekitRoomName;
  final String? livekitToken;
  final String? livekitUrl;
  final List<Participant> participants;
  final String? partnerId;

  const MatchStatusEvent({
    required this.userId,
    required this.status,
    this.queueId,
    this.waitingCount,
    this.estimatedSeconds,
    this.matchRoomId,
    this.voiceRoomId,
    this.livekitRoomName,
    this.livekitToken,
    this.livekitUrl,
    this.participants = const [],
    this.partnerId,
  });

  bool get isMatched => status == 'matched';
  bool get isSearching => status == 'queued' || status == 'searching';
  bool get isTerminal =>
      status == 'cancelled' || status == 'left' || status == 'idle';

  factory MatchStatusEvent.fromJson(Map<String, dynamic> json) {
    final parts = (json['participants'] as List<dynamic>?)
            ?.map((e) => Participant.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return MatchStatusEvent(
      userId: json['userId'] as String? ?? '',
      status: json['status'] as String? ?? 'idle',
      queueId: json['queueId'] as String?,
      waitingCount: json['waitingCount'] as int?,
      estimatedSeconds: json['estimatedSeconds'] as int?,
      matchRoomId: json['matchRoomId'] as String?,
      voiceRoomId: json['voiceRoomId'] as String?,
      livekitRoomName: json['livekitRoomName'] as String?,
      livekitToken: json['livekitToken'] as String?,
      livekitUrl: json['livekitUrl'] as String?,
      participants: parts,
      partnerId: json['partnerId'] as String?,
    );
  }
}

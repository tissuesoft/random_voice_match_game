class ChatMessage {
  final String id;
  final String matchRoomId;
  final String? senderId;
  final String? nickname;
  final String content;
  final String type; // user | system
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.matchRoomId,
    this.senderId,
    this.nickname,
    required this.content,
    this.type = 'user',
    required this.createdAt,
  });

  bool get isSystem => type == 'system';

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      matchRoomId: json['matchRoomId'] as String,
      senderId: json['senderId'] as String?,
      nickname: json['nickname'] as String?,
      content: json['content'] as String,
      type: json['type'] as String? ?? 'user',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

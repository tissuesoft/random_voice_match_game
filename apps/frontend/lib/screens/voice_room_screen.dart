import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/match_status.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/match_provider.dart';
import '../services/auth_service.dart';
import '../services/matching_service.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_panel.dart';

class VoiceRoomScreen extends StatefulWidget {
  const VoiceRoomScreen({super.key, required this.matchEvent});

  final MatchStatusEvent matchEvent;

  @override
  State<VoiceRoomScreen> createState() => _VoiceRoomScreenState();
}

class _VoiceRoomScreenState extends State<VoiceRoomScreen> {
  late final VoiceService _voice;
  bool _showGameBanner = true;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _voice = VoiceService();
    _initRoom();
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => _showGameBanner = false);
    });
  }

  Future<void> _initRoom() async {
    final chat = context.read<ChatProvider>();
    final matching = context.read<MatchingService>();
    final event = widget.matchEvent;
    final roomId = event.matchRoomId;
    if (roomId == null) return;

    chat.bindListeners();
    await chat.join(roomId);
    matching.notifyJoined(roomId);

    final url = event.livekitUrl;
    final token = event.livekitToken;
    if (url != null && token != null) {
      await _voice.connect(url: url, token: token);
    } else {
      // Fallback: fetch token from API
      try {
        final auth = context.read<AuthService>();
        final data = await auth.fetchVoiceToken(roomId);
        await _voice.connect(
          url: data['url'] as String? ?? '',
          token: data['token'] as String,
        );
      } catch (_) {
        // Graceful stub — chat still works
      }
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    context.read<ChatProvider>().leave();
    context.read<ChatProvider>().unbindListeners();
    _voice.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    if (_leaving) return;
    setState(() => _leaving = true);
    final roomId = widget.matchEvent.matchRoomId;
    try {
      if (roomId != null) {
        await context.read<AuthService>().leaveRoom(roomId);
      }
    } catch (_) {}
    context.read<ChatProvider>().leave();
    context.read<MatchProvider>().resetAfterLeave();
    await _voice.disconnect();
    if (!mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _addFriend() async {
    final partnerId = widget.matchEvent.partnerId;
    if (partnerId == null) return;
    try {
      await context.read<AuthService>().addFriend(partnerId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('친구 요청을 보냈습니다')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('친구 추가 실패: $e')),
      );
    }
  }

  Future<void> _report() async {
    final partnerId = widget.matchEvent.partnerId;
    if (partnerId == null) return;

    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => _ReportDialog(),
    );
    if (reason == null || reason.isEmpty) return;

    try {
      await context.read<AuthService>().report(
            reportedId: partnerId,
            reason: reason,
            matchRoomId: widget.matchEvent.matchRoomId,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('신고가 접수되었습니다')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('신고 실패: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.matchEvent;
    final me = context.watch<AuthProvider>().user?.id;
    final participants = event.participants;

    return Scaffold(
      body: Container(
        decoration: AppTheme.arcadePattern,
        child: SafeArea(
          child: Column(
            children: [
              if (_showGameBanner) _gameBanner(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    Text('보이스룸', style: AppTheme.brandTitle(size: 22)),
                    const Spacer(),
                    IconButton(
                      onPressed: _leaving ? null : _leave,
                      icon: const Icon(Icons.close),
                      tooltip: '나가기',
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _participantsRow(participants, me),
              ),
              _voiceControls(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: const ChatPanel(),
                ),
              ),
              _actionBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gameBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.lime, AppColors.limeDim],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.lime.withOpacity( 0.35),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Text(
        '🎮 게임 시작!',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.charcoal,
          fontWeight: FontWeight.w900,
          fontSize: 18,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _participantsRow(List<Participant> participants, String? meId) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: participants.map<Widget>((p) {
        final isMe = p.id == meId;
        return Chip(
          avatar: CircleAvatar(
            backgroundColor: isMe ? AppColors.lime : AppColors.teal,
            child: Text(
              (p.nickname ?? '?').substring(0, 1).toUpperCase(),
              style: TextStyle(
                color: isMe ? AppColors.charcoal : AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          label: Text(isMe ? '${p.displayName} (나)' : p.displayName),
          backgroundColor: AppColors.surface,
          side: BorderSide(
            color: isMe ? AppColors.lime : AppColors.surfaceElevated,
          ),
        );
      }).toList(),
    );
  }

  Widget _voiceControls() {
    return ListenableBuilder(
      listenable: _voice,
      builder: (_, __) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              if (_voice.isStubMode && !_voice.isConnecting)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.surfaceElevated),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _voice.error ??
                              '음성 서버 미연결 — 로컬 컨트롤만 동작합니다',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _controlBtn(
                    icon: _voice.isMuted ? Icons.mic_off : Icons.mic,
                    label: _voice.isMuted ? '음소거' : '마이크',
                    active: !_voice.isMuted,
                    onTap: _voice.toggleMute,
                  ),
                  const SizedBox(width: 16),
                  _controlBtn(
                    icon: _voice.isSpeakerOn
                        ? Icons.volume_up
                        : Icons.volume_off,
                    label: '스피커',
                    active: _voice.isSpeakerOn,
                    onTap: _voice.toggleSpeaker,
                  ),
                  if (_voice.isConnecting) ...[
                    const SizedBox(width: 16),
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _controlBtn({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        Material(
          color: active ? AppColors.teal : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 56,
              height: 56,
              child: Icon(
                icon,
                color: active ? AppColors.lime : AppColors.textSecondary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _actionBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.surfaceElevated)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _addFriend,
              icon: const Icon(Icons.person_add, size: 18),
              label: const Text('친구 추가'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.teal),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _report,
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: const Text('신고'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.surfaceElevated),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _leaving ? null : _leave,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.surfaceElevated,
            ),
            child: const Text('나가기'),
          ),
        ],
      ),
    );
  }
}

class _ReportDialog extends StatefulWidget {
  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  String _reason = 'spam';
  final _detail = TextEditingController();

  static const _reasons = [
    ('spam', '스팸/광고'),
    ('harassment', '괴롭힘'),
    ('inappropriate', '부적절한 언행'),
    ('cheating', '부정행위'),
    ('other', '기타'),
  ];

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.ink,
      title: const Text('신고하기'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            value: _reason,
            dropdownColor: AppColors.surface,
            decoration: const InputDecoration(labelText: '사유'),
            items: _reasons
                .map((r) => DropdownMenuItem(value: r.$1, child: Text(r.$2)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _reason = v);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _detail,
            maxLines: 2,
            decoration: const InputDecoration(labelText: '상세 (선택)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _reason),
          child: const Text('신고'),
        ),
      ],
    );
  }
}

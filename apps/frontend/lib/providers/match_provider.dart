import 'package:flutter/foundation.dart';
import '../models/game.dart';
import '../models/match_status.dart';
import '../services/matching_service.dart';

class MatchProvider extends ChangeNotifier {
  MatchProvider(this._matching);

  final MatchingService _matching;

  Game? _selectedGame;
  List<String> _selectedStyles = [];
  MatchStatusEvent? _status;
  bool _inQueue = false;

  Game? get selectedGame => _selectedGame;
  List<String> get selectedStyles => List.unmodifiable(_selectedStyles);
  MatchStatusEvent? get status => _status;
  bool get inQueue => _inQueue;
  bool get isMatched => _status?.isMatched ?? false;

  int get waitingCount => _status?.waitingCount ?? 0;
  int get estimatedSeconds => _status?.estimatedSeconds ?? 10;

  void selectGame(Game game) {
    _selectedGame = game;
    notifyListeners();
  }

  void setPlayStyles(List<String> styles) {
    _selectedStyles = List.from(styles);
    notifyListeners();
  }

  void listen() {
    _matching.onStatus(_handleStatus);
  }

  void _handleStatus(MatchStatusEvent event) {
    _status = event;
    _inQueue = event.isSearching;
    notifyListeners();
  }

  void startMatching() {
    final game = _selectedGame;
    if (game == null) return;
    _inQueue = true;
    _status = MatchStatusEvent(
      userId: '',
      status: 'queued',
      waitingCount: 0,
      estimatedSeconds: 10,
    );
    notifyListeners();
    _matching.startMatch(
      gameId: game.id,
      playStyles: _selectedStyles,
    );
  }

  void cancelMatching() {
    _matching.cancelMatch();
    _inQueue = false;
    _status = null;
    notifyListeners();
  }

  void resetAfterLeave() {
    _inQueue = false;
    _status = null;
    _selectedStyles = [];
    notifyListeners();
  }

  void clearSelection() {
    _selectedGame = null;
    _selectedStyles = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _matching.offStatus();
    super.dispose();
  }
}

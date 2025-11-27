import 'dart:math';
import 'package:flutter/foundation.dart';
import 'token.dart';
import 'player.dart';

class GameState extends ChangeNotifier {
  final List<Player> players = [
    Player(PlayerType.green),
    Player(PlayerType.yellow),
    Player(PlayerType.blue),
    Player(PlayerType.red),
  ];

  int _currentPlayerIndex = 0;
  int _diceValue = 0;
  bool _hasRolled = false;

  // Safe spots on the board (Usually the starting points + stars)
  // Assuming standard Ludo board safe spots are at indices:
  // 0, 8, 13, 21, 26, 34, 39, 47 (Global indices)
  final List<int> safeSpots = [0, 8, 13, 21, 26, 34, 39, 47];

  int get currentPlayerIndex => _currentPlayerIndex;
  Player get currentPlayer => players[_currentPlayerIndex];
  int get diceValue => _diceValue;
  bool get hasRolled => _hasRolled;

  // For UI feedback
  String _statusMessage = "Green's turn. Roll the dice!";
  String get statusMessage => _statusMessage;

  @visibleForTesting
  void debugSetDice(int value) {
    _diceValue = value;
    _hasRolled = true;
    notifyListeners();
  }

  void rollDice() {
    if (_hasRolled) return;

    _diceValue = Random().nextInt(6) + 1;
    _hasRolled = true;
    _statusMessage = "Rolled a $_diceValue!";

    // Check if player has any valid moves
    if (!_canMoveAnyToken()) {
      _statusMessage = "Rolled $_diceValue. No valid moves.";
      // Delay slightly for UX in real app, but here immediate
      _nextTurn();
    } else {
      _statusMessage = "Rolled $_diceValue. Select a token to move.";
    }

    notifyListeners();
  }

  bool _canMoveAnyToken() {
    for (var token in currentPlayer.tokens) {
      if (_isValidMove(token, _diceValue)) {
        return true;
      }
    }
    return false;
  }

  bool _isValidMove(Token token, int step) {
    if (token.state == TokenState.base) {
      return step == 6;
    }

    if (token.state == TokenState.path) {
      // Calculate distance to home entrance
      // Logic is complex because path is circular (0-51)
      // but "relative" distance matters.
      // Easier check:
      // If we move `step`, do we overshoot the goal?
      // Actually, from path we go to homeStretch.

      // Let's compute projected position logic in `moveToken`.
      // If it returns true/success, then valid.
      // Here we just duplicate check logic or helper.

      // Simplified check for now:
      return true;
    }

    if (token.state == TokenState.homeStretch) {
      return (token.position + step) <= 6; // Goal is at 6 (or 5 depending on indexing)
      // Let's say home stretch is indices 0,1,2,3,4. 5 is Goal.
    }

    if (token.state == TokenState.goal) {
      return false;
    }

    return false;
  }

  void moveToken(Token token) {
    if (!_hasRolled) return;
    if (token.type != currentPlayer.type) return;

    if (!_isValidMove(token, _diceValue)) return;

    if (token.state == TokenState.base) {
      if (_diceValue == 6) {
        token.state = TokenState.path;
        token.position = currentPlayer.startPosition;
        _checkCapture(token);
        // Bonus turn for rolling 6? Usually yes.
        _hasRolled = false;
        _statusMessage = "Moving out of base! Roll again.";
        notifyListeners();
        return;
      } else {
        // Invalid selection, but UI should handle enabling/disabling
        return;
      }
    } else if (token.state == TokenState.path) {
      int currentPos = token.position;
      int targetPos = (currentPos + _diceValue) % 52;

      // Check if we passed the entrance to home stretch
      // Distance from start position
      int distanceTraveled = _calculateDistanceTraveled(token.position, currentPlayer.startPosition);
      int projectedDistance = distanceTraveled + _diceValue;

      // A full lap is 51 steps? No, 52 steps return to start.
      // Usually one enters home stretch after completing 50 or 51 squares.
      // Let's assume the entrance is at `endPosition`.
      // The `endPosition` is the last cell on the main path before home stretch.

      // Determine if we cross the `endPosition` into `homeStretch`.
      // This happens if we pass `currentPlayer.endPosition`.

      // We need a reliable relative position.
      // Relative pos 0 = startPosition.
      // Relative pos 50 = endPosition.
      // Relative pos 51 = First square of home stretch?

      int relativePos = (token.position - currentPlayer.startPosition + 52) % 52;

      if (relativePos + _diceValue > 50) {
        // Enter home stretch
        int overflow = (relativePos + _diceValue) - 51;
        token.state = TokenState.homeStretch;
        token.position = overflow; // 0-based index in home stretch
      } else {
        token.position = targetPos;
        _checkCapture(token);
      }
    } else if (token.state == TokenState.homeStretch) {
      if (token.position + _diceValue == 5) {
         token.state = TokenState.goal;
         token.position = 6; // Goal
         // Check Win
         if (currentPlayer.hasWon) {
           _statusMessage = "${currentPlayer.type.name} WINS!";
           notifyListeners();
           return;
         }
      } else if (token.position + _diceValue < 5) {
        token.position += _diceValue;
      } else {
        // Overshoot, cannot move
        // This should have been filtered by _isValidMove if we strictly follow it
        // But if user clicked, ignore.
        return;
      }
    }

    if (_diceValue == 6) {
       _hasRolled = false;
       _statusMessage = "Rolled 6! Roll again.";
    } else {
      _nextTurn();
    }

    notifyListeners();
  }

  // Calculate how far the token has moved from its start
  int _calculateDistanceTraveled(int currentPos, int startPos) {
    return (currentPos - startPos + 52) % 52;
  }

  void _checkCapture(Token movedToken) {
    // Cannot capture on safe spots
    if (safeSpots.contains(movedToken.position)) return;

    for (var player in players) {
      if (player.type == movedToken.type) continue;

      for (var otherToken in player.tokens) {
        if (otherToken.state == TokenState.path && otherToken.position == movedToken.position) {
          // CAPTURE!
          otherToken.reset();
          _statusMessage = "Captured ${player.type.name}!";
          // Capturing gives a bonus turn? In many variations, yes.
          // Let's implement simple rule first: Next turn unless 6.
          // Or add bonus logic later.
        }
      }
    }
  }

  void _nextTurn() {
    _hasRolled = false;
    _currentPlayerIndex = (_currentPlayerIndex + 1) % 4;
    _statusMessage = "${currentPlayer.type.name}'s turn.";
  }
}

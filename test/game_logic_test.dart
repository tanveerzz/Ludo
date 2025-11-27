import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_game/models/game_state.dart';
import 'package:ludo_game/models/token.dart';
import 'package:ludo_game/models/player.dart';

void main() {
  group('Ludo Game Logic', () {
    late GameState gameState;

    setUp(() {
      gameState = GameState();
    });

    test('Initial state should be Green turn and all tokens in base', () {
      expect(gameState.currentPlayer.type, PlayerType.green);
      for (var p in gameState.players) {
        for (var t in p.tokens) {
          expect(t.state, TokenState.base);
        }
      }
    });

    test('Token cannot move from base on non-6', () {
      gameState.debugSetDice(5);
      var token = gameState.currentPlayer.tokens.first;
      gameState.moveToken(token);
      expect(token.state, TokenState.base);
    });

    test('Token moves to start on 6', () {
      gameState.debugSetDice(6);
      var token = gameState.currentPlayer.tokens.first;
      gameState.moveToken(token);
      expect(token.state, TokenState.path);
      expect(token.position, 0); // Green start is 0
    });

    test('Token moves along path', () {
      // First move out
      gameState.debugSetDice(6);
      var token = gameState.currentPlayer.tokens.first;
      gameState.moveToken(token);

      // Reset rolled state for next move?
      // In our logic, rolling 6 keeps turn but clears rolled flag?
      // "if (_diceValue == 6) { _hasRolled = false; ... }"
      expect(gameState.hasRolled, false);

      // Move 4 steps
      gameState.debugSetDice(4);
      gameState.moveToken(token);
      expect(token.position, 4);
    });
  });
}

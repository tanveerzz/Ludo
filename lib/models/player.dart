import 'token.dart';

class Player {
  final PlayerType type;
  final List<Token> tokens;

  // Starting position on the main path (0-51)
  int get startPosition {
    switch (type) {
      case PlayerType.green: return 0;
      case PlayerType.yellow: return 13;
      case PlayerType.blue: return 26;
      case PlayerType.red: return 39;
    }
  }

  // Position where token enters home stretch
  // This is the cell index on the main path just before the home stretch
  int get endPosition {
    // startPosition - 1 (modulo 52)
    return (startPosition - 1 + 52) % 52;
  }

  Player(this.type) : tokens = List.generate(4, (i) => Token(type, i));

  bool get hasWon => tokens.every((t) => t.state == TokenState.goal);
}

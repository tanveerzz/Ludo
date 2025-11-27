enum TokenState {
  base,       // In the starting box
  path,       // On the main 52-cell track
  homeStretch, // In the safe colored path to goal
  goal        // Finished
}

enum PlayerType {
  green,
  yellow,
  blue,
  red
}

class Token {
  final int id; // 0-3
  final PlayerType type;
  TokenState state;
  int position; // 0-51 on path, or 0-5 on homeStretch

  Token(this.type, this.id)
      : state = TokenState.base,
        position = 0;

  void reset() {
    state = TokenState.base;
    position = 0;
  }
}

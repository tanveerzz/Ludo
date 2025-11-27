import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';

class DiceWidget extends StatelessWidget {
  const DiceWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();

    return Column(
      children: [
        GestureDetector(
          onTap: gameState.hasRolled ? null : () => gameState.rollDice(),
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: gameState.hasRolled ? Colors.grey[300] : Colors.blueAccent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black, width: 2),
            ),
            child: Center(
              child: Text(
                gameState.hasRolled ? gameState.diceValue.toString() : "?",
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(gameState.hasRolled ? "Wait for move" : "Tap to Roll"),
      ],
    );
  }
}

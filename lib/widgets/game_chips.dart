import 'package:flutter/material.dart';

import '../models/game.dart';

/// Horizontal list of game chips. The first chip is "All games" (null id).
class GameChips extends StatelessWidget {
  const GameChips({
    super.key,
    required this.games,
    required this.selectedGameId,
    required this.onSelected,
  });

  final List<Game> games;
  final String? selectedGameId;
  final Function(String?) onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          _chip("All games", null),
          for (final game in games) _chip(game.name, game.id),
        ],
      ),
    );
  }

  Widget _chip(String label, String? gameId) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selectedGameId == gameId,
        showCheckmark: false,
        onSelected: (_) => onSelected(gameId),
      ),
    );
  }
}

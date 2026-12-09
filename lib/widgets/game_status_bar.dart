import 'package:flutter/material.dart';

import '../logic/game_engine.dart';

class GameStatusBar extends StatelessWidget {
  const GameStatusBar({
    super.key,
    required this.lives,
    required this.combo,
    required this.xp,
    required this.current,
    required this.total,
  });

  final int lives;
  final int combo;
  final int xp;
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  for (var i = 0; i < GameEngine.maxLives; i++)
                    Icon(
                      i < lives ? Icons.favorite : Icons.favorite_border,
                      color: Colors.red,
                    ),
                ],
              ),
              _Pill(icon: Icons.local_fire_department, text: 'x$combo'),
              _Pill(icon: Icons.star, text: '$xp XP'),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : current / total,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 2),
          Text('$current / $total',
              style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

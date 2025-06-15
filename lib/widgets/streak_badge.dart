import 'package:flutter/material.dart';
import '../models/redo.dart';

class StreakBadge extends StatelessWidget {
  final Redo redo;

  const StreakBadge({super.key, required this.redo});

  @override
  Widget build(BuildContext context) {
    IconData getIcon(StreakIcon streakIcon) {
      // If streak count is 0, always use refresh icon regardless of stored streakIcon
      if (redo.streakCount == 0) {
        return Icons.refresh;
      }
      
      switch (streakIcon) {
        case StreakIcon.refresh:
          return Icons.refresh;
        case StreakIcon.bolt:
          return Icons.bolt;
        case StreakIcon.star:
          return Icons.star;
        case StreakIcon.autoAwesome:
          return Icons.auto_awesome;
        case StreakIcon.autoGraph:
          return Icons.auto_graph;
        case StreakIcon.shield:
          return Icons.shield;
        case StreakIcon.localFireDepartment:
          return Icons.local_fire_department;
        case StreakIcon.localPolice:
          return Icons.local_police;
        case StreakIcon.militaryTech:
          return Icons.military_tech;
        case StreakIcon.emojiEvents:
          return Icons.emoji_events;
        case StreakIcon.favorite:
          return Icons.favorite;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            getIcon(redo.streakIcon),
            color: Colors.black87,
            size: 16,
          ),
          const SizedBox(width: 4),
          Text(
            '${redo.streakCount}',
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
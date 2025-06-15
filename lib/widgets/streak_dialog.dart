import 'package:flutter/material.dart';
import '../models/redo.dart';

class StreakDialog extends StatelessWidget {
  final String message;
  final StreakIcon oldIcon;
  final StreakIcon newIcon;
  final int? nextMilestone;
  final StreakIcon? nextIcon;
  final String? taskName;
  final String badgeName;

  const StreakDialog({
    super.key,
    required this.message,
    required this.oldIcon,
    required this.newIcon,
    this.nextMilestone,
    this.nextIcon,
    this.taskName,
    required this.badgeName,
  });

  @override
  Widget build(BuildContext context) {
    IconData getIcon(StreakIcon streakIcon) {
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

    String getBadgeName(StreakIcon? icon) {
      switch (icon) {
        case StreakIcon.bolt:
          return 'Bolt badge';
        case StreakIcon.star:
          return 'Star badge';
        case StreakIcon.autoAwesome:
          return 'Three Star badge';
        case StreakIcon.autoGraph:
          return 'Rising Star badge';
        case StreakIcon.shield:
          return 'Shield badge';
        case StreakIcon.localFireDepartment:
          return 'Fire badge';
        case StreakIcon.localPolice:
          return 'Star Shield badge';
        case StreakIcon.militaryTech:
          return 'Medal badge';
        case StreakIcon.emojiEvents:
          return 'Trophy badge';
        case StreakIcon.favorite:
          return 'Heart badge';
        default:
          return 'Unknown badge';
      }
    }

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      title: Text(
        'New $badgeName Earned!',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
        textAlign: TextAlign.center,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  getIcon(oldIcon),
                  size: 40.0,
                  color: Colors.grey,
                ),
                const Icon(
                  Icons.arrow_right_alt,
                  size: 40.0,
                  color: Colors.blue,
                ),
                Icon(
                  getIcon(newIcon),
                  size: 40.0,
                  color: Colors.amber,
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            Text(
              message,
              style: const TextStyle(fontSize: 16.0),
              textAlign: TextAlign.center,
            ),
            if (nextMilestone != null && nextIcon != null && taskName != null) ...[
              const SizedBox(height: 16.0),
              Text(
                'Next: Reach $nextMilestone times to earn the ${getBadgeName(nextIcon)} for \'$taskName\'!',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8.0),
              Icon(
                getIcon(nextIcon!),
                size: 40.0,
                color: Colors.green,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'OK',
            style: TextStyle(color: Colors.blue),
          ),
        ),
      ],
    );
  }
}
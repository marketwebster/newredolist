import 'package:flutter/services.dart';

enum TimePeriod { none, daily, weekly, monthly, quarterly, halfYearly, yearly }

extension TimePeriodExtension on TimePeriod {
  String get displayName {
    switch (this) {
      case TimePeriod.none:
        return 'Todo';
      case TimePeriod.daily:
        return 'Daily';
      case TimePeriod.weekly:
        return 'Weekly';
      case TimePeriod.monthly:
        return 'Monthly';
      case TimePeriod.quarterly:
        return 'Quarterly';
      case TimePeriod.halfYearly:
        return 'Half-Yearly';
      case TimePeriod.yearly:
        return 'Yearly';
    }
  }

  String get listDisplayName {
    switch (this) {
      case TimePeriod.none:
        return 'TODOS';
      case TimePeriod.daily:
        return 'DAILY';
      case TimePeriod.weekly:
        return 'WEEKLY';
      case TimePeriod.monthly:
        return 'MONTHLY';
      case TimePeriod.quarterly:
        return 'QUARTERLY';
      case TimePeriod.halfYearly:
        return 'HALF-YEARLY';
      case TimePeriod.yearly:
        return 'YEARLY';
    }
  }
}

enum StreakIcon {
  refresh,
  bolt,
  star,
  autoAwesome,
  autoGraph,
  shield,
  localFireDepartment,
  localPolice,
  militaryTech,
  emojiEvents,
  favorite
}

class Redo {
  final String id;
  final String title;
  final TimePeriod period;
  final int priority;
  final DateTime createdAt;
  final bool isCompleted;
  final bool enableStreak;
  final int streakCount;
  final DateTime? lastCompleted;
  final DateTime? lastSavedTime;
  final StreakIcon streakIcon;
  final DateTime? lastCheckedTime;
  final int userOrder;

  Redo({
    required this.id,
    required this.title,
    required this.period,
    required this.priority,
    required this.createdAt,
    this.isCompleted = false,
    this.enableStreak = false,
    this.streakCount = 0,
    this.lastCompleted,
    this.lastSavedTime,
    this.streakIcon = StreakIcon.refresh,
    this.lastCheckedTime,
    required this.userOrder,
  });

  Redo copyWith({
    String? id,
    String? title,
    TimePeriod? period,
    int? priority,
    DateTime? createdAt,
    bool? isCompleted,
    bool? enableStreak,
    int? streakCount,
    DateTime? lastCompleted,
    DateTime? lastSavedTime,
    bool setLastCompletedToNull = false,
    StreakIcon? streakIcon,
    DateTime? lastCheckedTime,
    int? userOrder,
  }) {
    return Redo(
      id: id ?? this.id,
      title: title ?? this.title,
      period: period ?? this.period,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      enableStreak: enableStreak ?? this.enableStreak,
      streakCount: streakCount ?? this.streakCount,
      lastCompleted: setLastCompletedToNull ? null : lastCompleted ?? this.lastCompleted,
      lastSavedTime: lastSavedTime ?? this.lastSavedTime,
      streakIcon: streakIcon ?? this.streakIcon,
      lastCheckedTime: lastCheckedTime ?? this.lastCheckedTime,
      userOrder: userOrder ?? this.userOrder,
    );
  }

  factory Redo.fromJson(Map<String, dynamic> json) {
    try {
      // Handle period based on what's in the database
      TimePeriod parsedPeriod;
      final periodValue = json['period'];
      if (periodValue is int) {
        // If stored as int index
        parsedPeriod = TimePeriod.values[periodValue];
      } else if (periodValue is String) {
        // Handle different formats for legacy data
        if (periodValue.contains('.')) {
          // Full enum string like 'TimePeriod.daily'
          final enumName = periodValue.split('.').last.trim();
          parsedPeriod = TimePeriod.values.firstWhere(
            (e) => e.toString().split('.').last == enumName,
            orElse: () => TimePeriod.none,
          );
        } else {
          // Just the enum name like 'daily'
          parsedPeriod = TimePeriod.values.firstWhere(
            (e) => e.toString().split('.').last == periodValue,
            orElse: () => TimePeriod.none,
          );
        }
      } else {
        // Default fallback
        parsedPeriod = TimePeriod.none;
      }

      // Handle streak icon based on what's in the database
      StreakIcon parsedStreakIcon;
      final streakIconValue = json['streakIcon'];
      if (streakIconValue is int) {
        // If stored as int index
        parsedStreakIcon = StreakIcon.values[streakIconValue];
      } else if (streakIconValue is String) {
        // Handle different formats for legacy data
        if (streakIconValue.contains('.')) {
          // Full enum string like 'StreakIcon.bolt'
          final enumName = streakIconValue.split('.').last.trim();
          parsedStreakIcon = StreakIcon.values.firstWhere(
            (e) => e.toString().split('.').last == enumName,
            orElse: () => StreakIcon.refresh,
          );
        } else {
          // Just the enum name like 'bolt'
          parsedStreakIcon = StreakIcon.values.firstWhere(
            (e) => e.toString().split('.').last == streakIconValue,
            orElse: () => StreakIcon.refresh,
          );
        }
      } else {
        // Default fallback
        parsedStreakIcon = StreakIcon.refresh;
      }

      // Handle boolean fields stored as integers
      bool isCompletedBool = false;
      if (json['isCompleted'] is int) {
        isCompletedBool = json['isCompleted'] == 1;
      } else if (json['isCompleted'] is bool) {
        isCompletedBool = json['isCompleted'];
      }

      bool enableStreakBool = false;
      if (json['enableStreak'] is int) {
        enableStreakBool = json['enableStreak'] == 1;
      } else if (json['enableStreak'] is bool) {
        enableStreakBool = json['enableStreak'];
      }

      // Parse userOrder from 'order' field with fallback to createdAt timestamp
      int userOrderValue;
      if (json['order'] != null) {
        userOrderValue = json['order'] is int ? json['order'] : int.tryParse(json['order'].toString()) ?? 0;
      } else {
        // Fallback to createdAt timestamp if available
        userOrderValue = DateTime.parse(json['createdAt'] as String).millisecondsSinceEpoch;
      }

      return Redo(
        id: json['id'] as String,
        title: json['title'] as String,
        period: parsedPeriod,
        priority: json['priority'] is int ? json['priority'] : int.tryParse(json['priority'].toString()) ?? 2,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isCompleted: isCompletedBool,
        enableStreak: enableStreakBool,
        streakCount: json['streakCount'] is int ? json['streakCount'] : int.tryParse(json['streakCount'].toString()) ?? 0,
        lastCompleted: json['lastCompleted'] != null
            ? DateTime.parse(json['lastCompleted'] as String)
            : null,
        lastSavedTime: json['lastSavedTime'] != null
            ? DateTime.parse(json['lastSavedTime'] as String)
            : null,
        streakIcon: parsedStreakIcon,
        lastCheckedTime: json['lastCheckedTime'] != null
            ? DateTime.parse(json['lastCheckedTime'] as String)
            : null,
        userOrder: userOrderValue,
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'period': period.index, // Store as integer index
      'priority': priority,
      'createdAt': createdAt.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0, // Use 1/0 for SQLite compatibility
      'enableStreak': enableStreak ? 1 : 0, // Use 1/0 for SQLite compatibility
      'streakCount': streakCount,
      'lastCompleted': lastCompleted?.toIso8601String(),
      'lastSavedTime': lastSavedTime?.toIso8601String(),
      'streakIcon': streakIcon.index, // Store as integer index
      'lastCheckedTime': lastCheckedTime?.toIso8601String(),
      'order': userOrder,
    };
  }

  Redo checkCompletion() {
    if (!isCompleted) {
      final now = DateTime.now();
      final lastChecked = lastCheckedTime ?? DateTime(2000);
      
      // Check if enough time has passed since last completion
      if (now.difference(lastChecked).inHours >= 24) {
        // Provide haptic feedback for streak milestones
        if ((streakCount + 1) % 5 == 0) {
          // Strong feedback for every 5th streak
          HapticFeedback.heavyImpact();
        } else if ((streakCount + 1) % 3 == 0) {
          // Medium feedback for every 3rd streak
          HapticFeedback.mediumImpact();
        } else {
          // Light feedback for regular streaks
          HapticFeedback.lightImpact();
        }

        // Return a new instance with updated values
        return copyWith(
          streakCount: streakCount + 1,
          lastCheckedTime: now,
        );
      }
    }
    return this;
  }
}

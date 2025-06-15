import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:math' as math;
import '../models/redo.dart';
import '../services/storage_service.dart';
import '../services/ad_service.dart';
import '../services/settings_service.dart';
import '../widgets/streak_dialog.dart';
import 'dart:async';
import 'package:flutter/services.dart';

class RedoProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  final AdService _adService = AdService();
  final SettingsService _settingsService;
  List<Redo> _redos = [];
  String _searchQuery = '';
  List<TimePeriod> _selectedFilters = TimePeriod.values.toList();
  List<int> _selectedPriorityFilters = [1, 2, 3];
  String _sortBy = 'userSort'; // Default sort by userSort
  bool _showCompleted = true;
  String? _previousSortBy; // Store previous sort for undo
  bool _isLoading = true;
  Timer? _checkTimer;
  int _newlyResetStreakCount = 0; // Added for snackbar

  RedoProvider(this._settingsService) {
    _loadRedos();
    _startPeriodicCheck();
  }

  List<Redo> get redos => _redos;

  String get searchQuery => _searchQuery;

  List<TimePeriod> get selectedFilters => _selectedFilters;

  List<int> get selectedPriorityFilters => _selectedPriorityFilters;

  String get sortBy => _sortBy;

  bool get showCompleted => _showCompleted;

  String? get previousSortBy => _previousSortBy;

  bool get isLoading => _isLoading;

  int get newlyResetStreakCount => _newlyResetStreakCount; // Added getter

  void clearNewlyResetStreakCount() { // Added method
    _newlyResetStreakCount = 0;
    // Optionally, you might notify listeners if something depends on this being reset immediately,
    // but for just clearing, it might not be necessary until the next actual streak reset.
  }
  
  /// Refreshes the list of redos from storage
  Future<void> refreshRedos() async {
    await _loadRedos();
  }

  Future<void> _loadRedos() async {
    try {
      _isLoading = true;
      notifyListeners();

      _redos = await _storageService.loadRedos();
      await checkAndResetPeriods();
      
      _redos.sort((a, b) {
        int periodCompare = a.period.index.compareTo(b.period.index);
        if (periodCompare != 0) return periodCompare;
        return a.userOrder.compareTo(b.userOrder);
      });

      _isLoading = false;
      notifyListeners();
    } catch (e) {

      _redos = [];
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> checkAndResetPeriods() async {
    final currentTime = DateTime.now();
    List<Redo> updatedRedos = [];
    int resetCountThisCheck = 0; // Local counter for this specific check

    for (var redo in _redos) {
      if (redo.period == TimePeriod.none) continue; // Skip todos
      if (!redo.enableStreak) continue; // Skip tasks with streak disabled
      
      // Skip if this is a new task that has never been completed
      if (redo.lastCompleted == null) continue;

      bool shouldReset = false;
      bool missedPeriod = false;

      switch (redo.period) {
        case TimePeriod.none:
          // This case is handled by the continue statement above
          break;
        case TimePeriod.daily: {
          final [hours, minutes] = _settingsService.dailyStartTime.split(':').map(int.parse).toList();
          final resetTime = DateTime(currentTime.year, currentTime.month, currentTime.day, hours, minutes);
          
          // If current time is before reset time, check against previous day's reset
          final checkTime = currentTime.isBefore(resetTime) 
              ? resetTime.subtract(const Duration(days: 1))
              : resetTime;
          
          // Only reset if we've crossed the reset time since last completion
          shouldReset = redo.lastCompleted?.isBefore(checkTime) ?? true;
          missedPeriod = currentTime.difference(checkTime).inDays > 1;
          break;
        }
        
        case TimePeriod.weekly:
          final weekStart = _settingsService.weekStart == 'monday' ? 1 : 0;
          final daysSinceWeekStart = (currentTime.weekday - weekStart) % 7;
          final resetTime = DateTime(currentTime.year, currentTime.month, currentTime.day)
              .subtract(Duration(days: daysSinceWeekStart));
          
          // Only reset if the task was completed in the previous period
          shouldReset = redo.lastCompleted?.isBefore(resetTime) ?? true;
          missedPeriod = currentTime.difference(resetTime).inDays > 7;
          break;
        
        case TimePeriod.monthly:
          final resetTime = DateTime(currentTime.year, currentTime.month, 1);
          // Only reset if the task was completed in the previous period
          shouldReset = redo.lastCompleted?.isBefore(resetTime) ?? true;
          missedPeriod = currentTime.month - (redo.lastCompleted?.month ?? currentTime.month) > 1;
          break;
        
        case TimePeriod.quarterly:
          final quarterStart = ((currentTime.month - 1) ~/ 3) * 3 + 1;
          final resetTime = DateTime(currentTime.year, quarterStart, 1);
          // Only reset if the task was completed in the previous period
          shouldReset = redo.lastCompleted?.isBefore(resetTime) ?? true;
          missedPeriod = (currentTime.year - (redo.lastCompleted?.year ?? currentTime.year)) * 12 + 
                        currentTime.month - (redo.lastCompleted?.month ?? currentTime.month) > 3;
          break;
        
        case TimePeriod.halfYearly:
          final halfYearStart = currentTime.month <= 6 ? 1 : 7;
          final resetTime = DateTime(currentTime.year, halfYearStart, 1);
          // Only reset if the task was completed in the previous period
          shouldReset = redo.lastCompleted?.isBefore(resetTime) ?? true;
          missedPeriod = (currentTime.year - (redo.lastCompleted?.year ?? currentTime.year)) * 12 + 
                        currentTime.month - (redo.lastCompleted?.month ?? currentTime.month) > 6;
          break;
        
        case TimePeriod.yearly:
          final resetTime = DateTime(currentTime.year, 1, 1);
          // Only reset if the task was completed in the previous period
          shouldReset = redo.lastCompleted?.isBefore(resetTime) ?? true;
          missedPeriod = currentTime.year - (redo.lastCompleted?.year ?? currentTime.year) > 1;
          break;
      }

      if (shouldReset) {
        // Check if the task was completed in the previous period
        bool completedInPreviousPeriod = false;
        
        switch (redo.period) {
          case TimePeriod.daily: {
            final [hours, minutes] = _settingsService.dailyStartTime.split(':').map(int.parse).toList();
            final todayResetTime = DateTime(currentTime.year, currentTime.month, currentTime.day, hours, minutes);

            DateTime mostRecentPassedResetTime;
            if (currentTime.isBefore(todayResetTime)) {
              // If current time is 02:00 (today) and reset is 06:00 (today),
              // the most recent reset that has passed was yesterday 06:00.
              mostRecentPassedResetTime = todayResetTime.subtract(const Duration(days: 1));
            } else {
              // If current time is 08:00 (today) and reset is 06:00 (today),
              // the most recent reset that has passed was today 06:00.
              mostRecentPassedResetTime = todayResetTime;
            }

            // The previous period is the 24 hours leading up to this mostRecentPassedResetTime.
            final previousPeriodStartTime = mostRecentPassedResetTime.subtract(const Duration(days: 1));
            
            completedInPreviousPeriod = redo.lastCompleted != null && 
                                      redo.lastCompleted!.isAfter(previousPeriodStartTime) && 
                                      redo.lastCompleted!.isBefore(mostRecentPassedResetTime);
            break;
          }
          
          case TimePeriod.weekly: {
            final weekStart = _settingsService.weekStart == 'monday' ? 1 : 0;
            final daysSinceWeekStart = (currentTime.weekday - weekStart) % 7;
            final thisWeekStart = DateTime(currentTime.year, currentTime.month, currentTime.day)
                .subtract(Duration(days: daysSinceWeekStart));
            final lastWeekStart = thisWeekStart.subtract(const Duration(days: 7));
            
            // Task was completed in previous week if lastCompleted is after last week's start
            completedInPreviousPeriod = redo.lastCompleted != null && redo.lastCompleted!.isAfter(lastWeekStart);
            break;
          }
          
          case TimePeriod.monthly: {
            final thisMonthStart = DateTime(currentTime.year, currentTime.month, 1);
            
            // Calculate last month's start date
            DateTime lastMonthStart;
            if (currentTime.month == 1) {
              lastMonthStart = DateTime(currentTime.year - 1, 12, 1);
            } else {
              lastMonthStart = DateTime(currentTime.year, currentTime.month - 1, 1);
            }
            
            // Task was completed in previous month if lastCompleted is after last month's start
            completedInPreviousPeriod = redo.lastCompleted != null && redo.lastCompleted!.isAfter(lastMonthStart);
            break;
          }
          
          case TimePeriod.quarterly: {
            final quarterStart = ((currentTime.month - 1) ~/ 3) * 3 + 1;
            final thisQuarterStart = DateTime(currentTime.year, quarterStart, 1);
            
            // Calculate last quarter's start date
            DateTime lastQuarterStart;
            if (quarterStart == 1) {
              lastQuarterStart = DateTime(currentTime.year - 1, 10, 1);
            } else {
              lastQuarterStart = DateTime(currentTime.year, quarterStart - 3, 1);
            }
            
            // Task was completed in previous quarter if lastCompleted is after last quarter's start
            completedInPreviousPeriod = redo.lastCompleted != null && redo.lastCompleted!.isAfter(lastQuarterStart);
            break;
          }
          
          case TimePeriod.halfYearly: {
            final halfYearStart = currentTime.month <= 6 ? 1 : 7;
            final thisHalfYearStart = DateTime(currentTime.year, halfYearStart, 1);
            
            // Calculate last half-year's start date
            DateTime lastHalfYearStart;
            if (halfYearStart == 1) {
              lastHalfYearStart = DateTime(currentTime.year - 1, 7, 1);
            } else {
              lastHalfYearStart = DateTime(currentTime.year, 1, 1);
            }
            
            // Task was completed in previous half-year if lastCompleted is after last half-year's start
            completedInPreviousPeriod = redo.lastCompleted != null && redo.lastCompleted!.isAfter(lastHalfYearStart);
            break;
          }
          
          case TimePeriod.yearly: {
            final thisYearStart = DateTime(currentTime.year, 1, 1);
            final lastYearStart = DateTime(currentTime.year - 1, 1, 1);
            
            // Task was completed in previous year if lastCompleted is after last year's start
            completedInPreviousPeriod = redo.lastCompleted != null && redo.lastCompleted!.isAfter(lastYearStart);
            break;
          }
          
          case TimePeriod.none:
          default:
            completedInPreviousPeriod = false;
        }
        
        // Reset completion status but maintain streak if completed in previous period
        if (!completedInPreviousPeriod && redo.enableStreak) {
          updatedRedos.add(redo.copyWith(
            isCompleted: false,
            streakCount: 0,
            streakIcon: StreakIcon.refresh,
          ));
          // Only increment if there was actually a streak to lose
          if (redo.streakCount > 0) {
            resetCountThisCheck++;
          }
        } else {
          // Just update completion status if task was completed in previous period
          updatedRedos.add(redo.copyWith(
            isCompleted: false,
          ));
        }
      }
    }

    if (updatedRedos.isNotEmpty) {
      for (var redo in updatedRedos) {
        await _storageService.saveRedo(redo);
      }
      _redos = _redos.map((r) => 
        updatedRedos.firstWhere((u) => u.id == r.id, orElse: () => r)
      ).toList();
      notifyListeners(); // THIS IS THE KEY FIX - uncommented
    }

    if (resetCountThisCheck > 0) {
      _newlyResetStreakCount = resetCountThisCheck;
      // If updatedRedos was empty, we still need to notify for the snackbar if streaks were reset.
      // If updatedRedos was not empty, this is a second notify, but ensures snackbar updates.
      notifyListeners(); 
    }
  }

  Future<void> addRedo(String title, TimePeriod period, int priority,
      {bool enableStreak = false}) async {
    final newOrder = DateTime.now().millisecondsSinceEpoch;

    final redo = Redo(
      id: const Uuid().v4(),
      title: title,
      period: period,
      priority: priority,
      createdAt: DateTime.now(),
      enableStreak: enableStreak,
      userOrder: newOrder,
    );
    _redos.add(redo);
    await _storageService.saveRedo(redo);
    notifyListeners();
  }

  Future<void> editRedo(String id, String title, TimePeriod period, int priority,
      {required bool enableStreak}) async {
    final index = _redos.indexWhere((redo) => redo.id == id);
    if (index != -1) {
      final originalRedo = _redos[index];
      _redos[index] = Redo(
        id: id,
        title: title,
        period: period,
        priority: priority,
        createdAt: originalRedo.createdAt,
        isCompleted: originalRedo.isCompleted,
        enableStreak: enableStreak,
        streakCount: enableStreak ? originalRedo.streakCount : 0,
        lastCompleted: enableStreak ? originalRedo.lastCompleted : null,
        streakIcon: originalRedo.streakIcon,
        userOrder: originalRedo.userOrder,
      );
      await _storageService.saveRedo(_redos[index]);
      notifyListeners();
    }
  }

  Future<Redo> deleteRedo(String id) async {
    final redo = _redos.firstWhere((r) => r.id == id);
    _redos.removeWhere((r) => r.id == id);
    notifyListeners();
    await _storageService.deleteRedo(id);
    HapticFeedback.heavyImpact();
    return redo;
  }

  void undoDelete(Redo redo) {
    _redos.add(redo);
    notifyListeners();
    _storageService.saveRedo(redo);
    HapticFeedback.mediumImpact();
  }

  Future<void> toggleRedo(String id, BuildContext context) async {
    final index = _redos.indexWhere((redo) => redo.id == id);
    if (index != -1) {
      final originalRedo = _redos[index];
      final wasCompleted = originalRedo.isCompleted;
      final newIsCompleted = !originalRedo.isCompleted;
      
      // Add haptic feedback
      if (newIsCompleted) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
      
      // Calculate new streak count
      int newStreakCount = originalRedo.streakCount;
      
      // If task has streak enabled
      if (originalRedo.enableStreak) {
        if (newIsCompleted) {
          // Will be handled by _updateStreak later
        } else {
          // User is unchecking a task - decrease streak (but not below 0)
          newStreakCount = math.max(0, originalRedo.streakCount - 1);
        }
      }
      
      _redos[index] = Redo(
        id: originalRedo.id,
        title: originalRedo.title,
        period: originalRedo.period,
        priority: originalRedo.priority,
        createdAt: originalRedo.createdAt,
        isCompleted: newIsCompleted,
        enableStreak: originalRedo.enableStreak,
        streakCount: newStreakCount,
        lastCompleted: newIsCompleted ? DateTime.now() : originalRedo.lastCompleted,
        lastSavedTime: DateTime.now(),
        streakIcon: originalRedo.enableStreak ? _getStreakIcon(newStreakCount, originalRedo.period) : originalRedo.streakIcon,
        userOrder: originalRedo.userOrder,
      );
      
      final updatedRedo = _redos[index];
  
      if (updatedRedo.enableStreak && updatedRedo.isCompleted) {
        final newStreakCount = await _updateStreak(updatedRedo, context);
        _redos[index] = Redo(
          id: updatedRedo.id,
          title: updatedRedo.title,
          period: updatedRedo.period,
          priority: updatedRedo.priority,
          createdAt: updatedRedo.createdAt,
          isCompleted: true,
          enableStreak: updatedRedo.enableStreak,
          streakCount: newStreakCount,
          lastCompleted: updatedRedo.lastCompleted,
          streakIcon: _getStreakIcon(newStreakCount, updatedRedo.period),
          userOrder: updatedRedo.userOrder,
        );
      } else if (!updatedRedo.isCompleted) {
        _redos[index] = Redo(
          id: updatedRedo.id,
          title: updatedRedo.title,
          period: updatedRedo.period,
          priority: updatedRedo.priority,
          createdAt: updatedRedo.createdAt,
          isCompleted: false,
          enableStreak: updatedRedo.enableStreak,
          streakCount: updatedRedo.enableStreak ? updatedRedo.streakCount : 0,
          lastCompleted: null,
          streakIcon: updatedRedo.enableStreak ? _getStreakIcon(updatedRedo.streakCount, updatedRedo.period) : StreakIcon.refresh,
          userOrder: originalRedo.userOrder,
        );
      }
  
      final finalRedoAfterToggleAndStreak = _redos[index];
      await _storageService.saveRedo(finalRedoAfterToggleAndStreak);
      notifyListeners();
  
      if (finalRedoAfterToggleAndStreak.isCompleted && !wasCompleted) {
        _adService.showInterstitialAd();
      }
    }
  }

  StreakIcon _getStreakIcon(int streakCount, TimePeriod period) {
    if (period == TimePeriod.daily) {
      if (streakCount >= 1000) return StreakIcon.emojiEvents;
      if (streakCount >= 365) return StreakIcon.militaryTech;
      if (streakCount >= 254) return StreakIcon.localFireDepartment;
      if (streakCount >= 90) return StreakIcon.localPolice;
      if (streakCount >= 21) return StreakIcon.shield;
      if (streakCount >= 7) return StreakIcon.star;
      if (streakCount >= 3) return StreakIcon.bolt;
      return StreakIcon.refresh;
    } else {
      if (streakCount >= 100) return StreakIcon.favorite;
      if (streakCount >= 50) return StreakIcon.localFireDepartment;
      if (streakCount >= 20) return StreakIcon.shield;
      if (streakCount >= 10) return StreakIcon.autoAwesome;
      if (streakCount >= 5) return StreakIcon.star;
      if (streakCount >= 3) return StreakIcon.bolt;
      return StreakIcon.refresh;
    }
  }

  final Map<int, StreakIcon> _dailyMilestones = {
    3: StreakIcon.bolt,
    7: StreakIcon.star,
    21: StreakIcon.shield,
    90: StreakIcon.localPolice,
    254: StreakIcon.localFireDepartment,
    365: StreakIcon.militaryTech,
    1000: StreakIcon.emojiEvents,
  };

  final Map<int, StreakIcon> _nonDailyMilestones = {
    3: StreakIcon.bolt,
    5: StreakIcon.star,
    10: StreakIcon.autoAwesome,
    20: StreakIcon.shield,
    50: StreakIcon.localFireDepartment,
    100: StreakIcon.favorite,
  };

  Future<int> _updateStreak(Redo redo, BuildContext context) async {
    int newStreakCount = redo.streakCount;
    if (redo.lastCompleted == null) {
      newStreakCount = 1;
    } else {
      final now = DateTime.now();
      final lastCompleted = redo.lastCompleted!;
      bool isConsecutive = false;

      switch (redo.period) {
        case TimePeriod.daily:
          isConsecutive = now.difference(lastCompleted).inDays <= 1;
          break;
        case TimePeriod.weekly:
          isConsecutive = now.difference(lastCompleted).inDays <= 7;
          break;
        case TimePeriod.monthly:
          isConsecutive = now.difference(lastCompleted).inDays <= 30;
          break;
        case TimePeriod.quarterly:
          isConsecutive = now.difference(lastCompleted).inDays <= 90;
          break;
        case TimePeriod.halfYearly:
          isConsecutive = now.difference(lastCompleted).inDays <= 180;
          break;
        case TimePeriod.yearly:
          isConsecutive = now.difference(lastCompleted).inDays <= 365;
          break;
        case TimePeriod.none:
          isConsecutive = false;
          break;
      }

      if (isConsecutive) {
        newStreakCount = redo.streakCount + 1;
      } else {
        newStreakCount = 1;
      }
    }

    final oldIcon = _getStreakIcon(_redos.firstWhere((r) => r.id == redo.id).streakCount, redo.period);
    final newIcon = _getStreakIcon(newStreakCount, redo.period);
    final milestones = redo.period == TimePeriod.daily ? _dailyMilestones : _nonDailyMilestones;

    // Show dialog for any icon change, not just milestones
    if (oldIcon != newIcon) {
      String message;
      String badgeName;

      if (redo.period == TimePeriod.daily) {
        switch (newStreakCount) {
          case 3:
            message = "You've earned the Bolt badge for completing '${redo.title}' 3 times! A great start to your streak!";
            badgeName = "Bolt badge";
            break;
          case 7:
            message = "You've earned the Star badge for completing '${redo.title}' 7 times! One week strong—keep it up!";
            badgeName = "Star badge";
            break;
          case 21:
            message = "Your Habit Badge at 21 days! Research suggests this is a key milestone for building habits. Keep it up!";
            badgeName = "Habit Badge";
            break;
          case 90:
            message = "Your Star Badge at 90 days! Studies show this is when habits become second nature. Amazing work!";
            badgeName = "Star Badge";
            break;
          case 254:
            message = "You're on fire at 254 days! Research highlights this as a major milestone for rock-solid habits.";
            badgeName = "Fire Badge";
            break;
          case 365:
            message = "You've earned the Medal badge for completing '${redo.title}' 365 times! This is your medal for a year of dedication!";
            badgeName = "Medal badge";
            break;
          case 1000:
            message = "Congratulations, you've reached the final milestone for completing '${redo.title}' 1000 times! I think you should reward yourself!";
            badgeName = "Trophy badge";
            break;
          default:
            message = "Your streak continues! Keep up the great work!";
            badgeName = "Streak Badge";
        }
      } else {
        switch (newStreakCount) {
          case 3:
            message = "You've earned the Bolt badge for completing '${redo.title}' 3 times!";
            badgeName = "Bolt badge";
            break;
          case 5:
            message = "You've earned the Star badge for completing '${redo.title}' 5 times!";
            badgeName = "Star badge";
            break;
          case 10:
            message = "You've earned the Sparkle badge for completing '${redo.title}' 10 times!";
            badgeName = "Sparkle badge";
            break;
          case 20:
            message = "You've earned the Shield badge for completing '${redo.title}' 20 times!";
            badgeName = "Shield badge";
            break;
          case 50:
            message = "You've earned the Fire badge for completing '${redo.title}' 50 times!";
            badgeName = "Fire badge";
            break;
          case 100:
            message = "You've earned the Heart badge for completing '${redo.title}' 100 times!";
            badgeName = "Heart badge";
            break;
          default:
            message = "Your streak continues! Keep up the great work!";
            badgeName = "Streak Badge";
        }
      }

      int? nextMilestone;
      StreakIcon? nextIcon;

      for (var entry in milestones.entries) {
        if (entry.key > newStreakCount) {
          nextMilestone = entry.key;
          nextIcon = entry.value;
          break;
        }
      }

      showDialog(
        context: context,
        builder: (context) => StreakDialog(
          message: message,
          oldIcon: oldIcon,
          newIcon: newIcon,
          nextMilestone: nextMilestone,
          nextIcon: nextIcon,
          taskName: redo.title,
          badgeName: badgeName,
        ),
      );
    }

    return newStreakCount;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleFilter(TimePeriod period) {
    if (_selectedFilters.contains(period)) {
      _selectedFilters.remove(period);
    } else {
      _selectedFilters.add(period);
    }
    notifyListeners();
  }

  void selectAllFilters() {
    _selectedFilters = TimePeriod.values.toList();
    notifyListeners();
  }

  void clearFilters() {
    _selectedFilters = [];
    notifyListeners();
  }

  void togglePriorityFilter(int priority) {
    if (_selectedPriorityFilters.contains(priority)) {
      _selectedPriorityFilters.remove(priority);
    } else {
      _selectedPriorityFilters.add(priority);
    }
    notifyListeners();
  }

  void selectAllPriorityFilters() {
    _selectedPriorityFilters = [1, 2, 3];
    notifyListeners();
  }

  void clearPriorityFilters() {
    _selectedPriorityFilters = [];
    notifyListeners();
  }

  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    notifyListeners();
  }

  void revertSortBy() {
    if (_previousSortBy != null) {
      _sortBy = _previousSortBy!;
      _previousSortBy = null;
      notifyListeners();
    }
  }

  void toggleShowCompleted() {
    _showCompleted = !_showCompleted;
    notifyListeners();
  }

  void reorderRedos(int oldIndexInPeriod, int newIndexInPeriod, TimePeriod period) {
    if (_sortBy != 'userSort') {
      _previousSortBy = _sortBy;
      _sortBy = 'userSort';
    } else {
      _previousSortBy = null; // Clear to prevent SnackBar on Manual Sort reordering
    }

    // Get all redos for this period and sort them by current userOrder
    var redosInPeriod = _redos
        .where((redo) => redo.period == period)
        .toList()
      ..sort((a, b) => a.userOrder.compareTo(b.userOrder));

    if (oldIndexInPeriod < 0 || 
        oldIndexInPeriod >= redosInPeriod.length ||
        newIndexInPeriod < 0 ||
        newIndexInPeriod >= redosInPeriod.length) {
      return;
    }

    // Move the item in the local list
    final Redo movedRedo = redosInPeriod[oldIndexInPeriod];
    redosInPeriod.removeAt(oldIndexInPeriod);
    redosInPeriod.insert(newIndexInPeriod, movedRedo);

    // Update the userOrder for all items in the period
    for (int i = 0; i < redosInPeriod.length; i++) {
      final redoToUpdate = redosInPeriod[i];
      final masterListIndex = _redos.indexWhere((r) => r.id == redoToUpdate.id);
      if (masterListIndex != -1) {
        _redos[masterListIndex] = _redos[masterListIndex].copyWith(
          userOrder: i * 1000, // Use consistent increments
        );
      }
    }


    // Save changes and notify listeners
    _storageService.saveAllRedos(_redos);
    notifyListeners();
  }

  Map<TimePeriod, List<Redo>> groupRedosByPeriod() {
    final filteredRedos = _redos.where((redo) {
      final matchesSearch = redo.title.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesFilter = _selectedFilters.contains(redo.period);
      final matchesPriority = _selectedPriorityFilters.contains(redo.priority);
      final matchesCompleted = _showCompleted || !redo.isCompleted;
      return matchesSearch && matchesFilter && matchesPriority && matchesCompleted;
    }).toList();

    final groupedRedos = <TimePeriod, List<Redo>>{};
    // Initialize with none (todos) first
    groupedRedos[TimePeriod.none] = [];
    // Then add other periods
    for (var period in TimePeriod.values.where((p) => p != TimePeriod.none)) {
      groupedRedos[period] = [];
    }

    for (var redo in filteredRedos) {
      groupedRedos[redo.period]!.add(redo);
    }

    for (var period in TimePeriod.values) {
      final periodRedos = groupedRedos[period]!;
      periodRedos.sort((a, b) {
        int compareResult = 0;
        if (_sortBy == 'createdAt') {
          compareResult = a.createdAt.compareTo(b.createdAt);
        } else if (_sortBy == 'priorityDesc') {
          compareResult = a.priority.compareTo(b.priority);
        } else if (_sortBy == 'priorityAsc') {
          compareResult = b.priority.compareTo(a.priority);
        } else if (_sortBy == 'streakDesc') {
          compareResult = b.streakCount.compareTo(a.streakCount);
        } else if (_sortBy == 'streakAsc') {
          compareResult = a.streakCount.compareTo(b.streakCount);
        } else if (_sortBy == 'userSort') {
          compareResult = a.userOrder.compareTo(b.userOrder);
        }
        if (compareResult == 0 && _sortBy != 'userSort') {
          return a.userOrder.compareTo(b.userOrder);
        }
        return compareResult;
      });
    }
    return groupedRedos;
  }

  Future<void> shareRedos(BuildContext context) async {
    final groupedRedos = groupRedosByPeriod();
    final StringBuffer buffer = StringBuffer();

    for (var entry in groupedRedos.entries) {
      final period = entry.key;
      final redos = entry.value;

      if (redos.isNotEmpty) {
        buffer.writeln(period.displayName);
        buffer.writeln('-' * period.displayName.length);

        for (var redo in redos) {
          String prefix = redo.isCompleted ? '\u25A3' : '\u25A1';
          buffer.writeln('$prefix ${redo.title}');
        }
        buffer.writeln();
      }
    }

    String result = buffer.toString().trimRight();
    if (result.isEmpty) {
      result = "No redos to share.";
    } else {
      result += '\n'; // Add a newline at the end
    }
    Share.share(result);
    HapticFeedback.lightImpact();
  }

  void _startPeriodicCheck() {
    // Cancel existing timer if any
    _checkTimer?.cancel();
    
    // Check every 5 minutes
    _checkTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      checkAndResetPeriods();
    });
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    super.dispose();
  }
}
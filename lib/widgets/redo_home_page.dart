import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../models/redo.dart';
import '../services/settings_service.dart';
import 'bottom_sheet_header.dart';
import '../services/ad_service.dart';
import '../providers/redo_provider.dart';
import '../widgets/task_form.dart';
import '../widgets/task_card.dart';
import '../widgets/settings_page.dart';
import '../widgets/info_page.dart';
import '../widgets/gradient_background.dart';
import '../widgets/hold_to_reorder_list.dart';
import 'package:flutter/services.dart';
import 'welcome_dialog.dart';
import '../utils/sound_utils.dart';
import 'package:flutter/scheduler.dart'; // Required for TickerMode

class RedoHomePage extends StatefulWidget {
  final SettingsService settingsService;
  final Function(Color) onColorThemeChanged;
  final Color primaryColor;

  const RedoHomePage({
    super.key,
    required this.settingsService,
    required this.onColorThemeChanged,
    required this.primaryColor,
  });

  @override
  State<RedoHomePage> createState() => _RedoHomePageState();
}

class _RedoHomePageState extends State<RedoHomePage> with WidgetsBindingObserver { 
  final TextEditingController _searchController = TextEditingController();
  TimePeriod _selectedPeriod = TimePeriod.daily;
  bool _isFilterExpanded = false;
  bool _isPriorityFilterExpanded = false;
  bool _isSortExpanded = false;
  final int _priority = 2;
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;
  // Timer? _periodicCheckTimer; // For Option B if chosen later

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); 
    
    _searchController.addListener(() {
      if (mounted) {
        Provider.of<RedoProvider>(context, listen: false)
            .setSearchQuery(_searchController.text.toLowerCase());
      }
    });
    
    _initializeAds();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _listenForStreakResets(); 
      
      WelcomeDialog.show(context);
      
      final adService = AdService();
      adService.onAppOpened(); 
    });
  }

  // MODIFIED dispose method
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // Existing + new logic
    _searchController.dispose();                 // Existing logic
    _bannerAd?.dispose();                        // Existing logic
    // _periodicCheckTimer?.cancel();            // For Option B if chosen later
    
    // Remove the listener for streak resets
    if (mounted) { // Check if mounted before accessing provider
        Provider.of<RedoProvider>(context, listen: false).removeListener(_showStreakResetSnackbar);
    }
    
    super.dispose();                             // Existing logic
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      if (mounted) {
        Provider.of<RedoProvider>(context, listen: false).checkAndResetPeriods();
      }
    }
  }

  void _listenForStreakResets() {
    final redoProvider = Provider.of<RedoProvider>(context, listen: false);
    SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        redoProvider.addListener(_showStreakResetSnackbar);
    });
  }

  void _showStreakResetSnackbar() {
    if (!mounted) return;
    final redoProvider = Provider.of<RedoProvider>(context, listen: false);
    final count = redoProvider.newlyResetStreakCount;

    if (count > 0) {
      final message = count == 1 ? "1 Streak reset" : "$count streaks reset";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
        ),
      );
      redoProvider.clearNewlyResetStreakCount(); 
    }
  }

  Future<void> _initializeAds() async {
    try {
      // Initialize with no banner ad
      if (mounted) {
        setState(() {
          _bannerAd = null;
          _isBannerAdLoaded = false;
        });
      }
      
      final adService = AdService();
      await adService.initialize();
      
      if (!mounted) return;
      
      // Create and load banner ad
      final bannerAd = await adService.createBannerAd(BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() {
            _bannerAd = ad as BannerAd;  // Use the provided ad parameter
            _isBannerAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          // Failed to load banner ad
          ad.dispose();
          if (mounted) {
            setState(() {
              _bannerAd = null;
              _isBannerAdLoaded = false;
            });
          }
        },
        onAdOpened: (ad) {},
        onAdClosed: (ad) {},
      ));
      
      if (bannerAd != null && mounted) {
        setState(() {
          _bannerAd = bannerAd;
        });
        bannerAd.load();
      }
    } catch (e) {
      // Error initializing ads
    }
  }

  Future<void> _showAddRedoBottomSheet() async {
    if (!mounted) return;
    final context = this.context;
    
    await SoundUtils.playTapSound();
    if (!mounted) return;
  
    final TextEditingController titleController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    TimePeriod selectedPeriod = _selectedPeriod;
    int selectedPriority = _priority;

    HapticFeedback.lightImpact();
    if (!mounted) return;
    
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return GradientBottomSheet(
          title: 'Add Task',
          primaryColor: widget.primaryColor,
          showCloseButton: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                  left: 16.0,
                  right: 16.0,
                  top: 16.0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8.0),
                    TaskForm(
                      controller: titleController,
                      selectedPeriod: selectedPeriod,
                      formKey: formKey,
                      onPeriodChanged: (value) {
                        selectedPeriod = value;
                        setState(() {
                          _selectedPeriod = value;
                        });
                      },
                      onPriorityChanged: (value) {
                        selectedPriority = value;
                      },
                      onAdd: (bool newEnableStreak) {
                        if (formKey.currentState!.validate()) {
                          final provider = Provider.of<RedoProvider>(context, listen: false);
                          provider.addRedo(
                            titleController.text,
                            selectedPeriod,
                            selectedPriority,
                            enableStreak: newEnableStreak,
                          );
                          HapticFeedback.mediumImpact();
                          Navigator.pop(context);
                        }
                      },
                      textColor: Colors.black87,
                      showAddButton: true,
                    ),
                    const SizedBox(height: 24.0),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _showMenu(BuildContext context) async {
    await SoundUtils.playTapSound();
    if (!mounted) return;
    
    final lightVariant = Color.lerp(widget.primaryColor, Colors.white, 0.8)!;
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return SafeArea(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.white, lightVariant],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20.0),
                topRight: Radius.circular(20.0),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: widget.primaryColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20.0),
                      topRight: Radius.circular(20.0),
                    ),
                  ),
                  child: const Text(
                    'Menu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.settings, color: widget.primaryColor),
                  title: const Text('Settings'),
                  onTap: () async {
                    await SoundUtils.playTapSound();
                    if (!mounted) return;
                    Navigator.pop(context);
                    HapticFeedback.lightImpact();
                    if (!mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SettingsPage(
                          settingsService: widget.settingsService,
                          onColorThemeChanged: widget.onColorThemeChanged,
                          primaryColor: widget.primaryColor,
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: Icon(Icons.info, color: widget.primaryColor),
                  title: const Text('Info', style: TextStyle(color: Colors.black87)),
                  onTap: () async {
                    if (!mounted) return;
                    final context = this.context;
                    await SoundUtils.playTapSound();
                    if (!mounted) return;
                    
                    Navigator.pop(context);
                    HapticFeedback.lightImpact();
                    
                    if (!mounted) return;
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => InfoPage(
                          primaryColor: widget.primaryColor,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _toggleRedo(String id) async {
    await SoundUtils.playTapSound();
    if (!mounted) return;
    
    Provider.of<RedoProvider>(context, listen: false).toggleRedo(id, context);
    ScaffoldMessenger.of(context).clearSnackBars();
    
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          Provider.of<RedoProvider>(context, listen: false)
                  .redos
                  .firstWhere((r) => r.id == id)
                  .isCompleted
              ? 'Task marked as complete!'
              : 'Task marked as incomplete!',
        ),
        backgroundColor: widget.primaryColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmDelete(String id) async {
    await SoundUtils.playTapSound();
    if (!mounted) return;
    
    final provider = Provider.of<RedoProvider>(context, listen: false);
    final deletedRedo = await provider.deleteRedo(id);
    
    if (!mounted) return;
    
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.hideCurrentSnackBar();
    
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: const Text('Task deleted!'),
        backgroundColor: const Color(0xFFEF4444),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () async {
            await SoundUtils.playTapSound();
            if (mounted) {
              provider.undoDelete(deletedRedo);
            }
          },
        ),
      ),
    );
  }

  Future<void> _editRedo(String id, String title, TimePeriod period, int priority, {bool enableStreak = false}) async {
    await SoundUtils.playTapSound();
    if (!mounted) return;
    
    Provider.of<RedoProvider>(context, listen: false).editRedo(
      id,
      title,
      period,
      priority,
      enableStreak: enableStreak,
    );
  }

  @override
  Widget build(BuildContext context) {
    final redoProvider = Provider.of<RedoProvider>(context);
    final groupedRedos = redoProvider.groupRedosByPeriod();
    final isLargeScreen = MediaQuery.of(context).size.width > 600;
    final appBarHeight = AppBar().preferredSize.height;
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final horizontalPadding = isLargeScreen ? 48.0 : 16.0;
    final verticalPadding = isLargeScreen ? 32.0 : 16.0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: widget.primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: const Icon(
                Icons.format_indent_increase,
                size: 28.0,
                color: Colors.white,
              ),
              onPressed: () async {
                await SoundUtils.playTapSound();
                if (!mounted) return;
                Scaffold.of(context).openDrawer();
              },
              tooltip: 'Open filter options drawer',
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.share,
              color: Colors.white,
            ),
            onPressed: () async {
              await SoundUtils.playTapSound();
              if (!mounted) return;
              Provider.of<RedoProvider>(context, listen: false).shareRedos(context);
            },
            tooltip: 'Share Redos',
          ),
          IconButton(
            icon: const Icon(
              Icons.menu,
              color: Colors.white,
            ),
            onPressed: () async {
              await _showMenu(context);
            },
            tooltip: 'Open menu',
          ),
        ],
      ),
      drawer: Drawer(
        width: isLargeScreen ? MediaQuery.of(context).size.width * 0.4 : null, // 40% of screen width on large screens
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              height: appBarHeight + statusBarHeight,
              color: widget.primaryColor,
              padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 8.0),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'Filter Redos',
                  style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
                    color: Colors.white,
                  ) ??
                      const TextStyle(
                        color: Colors.white,
                        fontSize: 20.0,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                isLargeScreen ? 48.0 : 16.0,
                16.0,
                isLargeScreen ? 48.0 : 16.0,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.black87),
                    decoration: InputDecoration(
                      labelText: 'Search Redos',
                      labelStyle: const TextStyle(color: Colors.black87),
                      suffixIcon: _searchController.text.isEmpty
                          ? IconButton(
                        icon: Icon(
                          Icons.search,
                          color: widget.primaryColor,
                        ),
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          Navigator.of(context).pop();
                        },
                      )
                          : IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          redoProvider.setSearchQuery('');
                          FocusScope.of(context).unfocus();
                        },
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: widget.primaryColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: widget.primaryColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ExpansionTile(
                    initiallyExpanded: _isFilterExpanded,
                    title: const Text(
                      'Filter by Period',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: Icon(
                      _isFilterExpanded ? Icons.close : Icons.expand_more,
                      color: widget.primaryColor,
                    ),
                    onExpansionChanged: (expanded) =>
                        setState(() => _isFilterExpanded = expanded),
                    children: [
                      CheckboxListTile(
                        title: const Text('All'),
                        value: redoProvider.selectedFilters.length == TimePeriod.values.length,
                        activeColor: widget.primaryColor,
                        onChanged: (selected) {
                          if (selected == true) {
                            redoProvider.selectAllFilters();
                          } else {
                            redoProvider.clearFilters();
                          }
                        },
                      ),
                      ...TimePeriod.values.where((p) => p != TimePeriod.none).map((period) =>
                        CheckboxListTile(
                          title: Text(period.displayName),
                          value: redoProvider.selectedFilters.contains(period),
                          activeColor: widget.primaryColor,
                          onChanged: (selected) {
                            redoProvider.toggleFilter(period);
                          },
                        ),
                      ),
                    ],
                  ),
                  ExpansionTile(
                    initiallyExpanded: _isPriorityFilterExpanded,
                    title: const Text(
                      'Filter by Priority',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: Icon(
                      _isPriorityFilterExpanded
                          ? Icons.close
                          : Icons.expand_more,
                      color: widget.primaryColor,
                    ),
                    onExpansionChanged: (expanded) =>
                        setState(() => _isPriorityFilterExpanded = expanded),
                    children: [
                      CheckboxListTile(
                        title: const Text('All'),
                        value: redoProvider.selectedPriorityFilters.length == 3,
                        activeColor: widget.primaryColor,
                        onChanged: (selected) {
                          if (selected == true) {
                            redoProvider.selectAllPriorityFilters();
                          } else {
                            redoProvider.clearPriorityFilters();
                          }
                        },
                      ),
                      ...List.generate(3, (index) {
                        final priority = index + 1;
                        final romanNumeral = priority == 1 ? 'I' : priority == 2 ? 'II' : 'III';
                        final text = priority == 1 ? 'High' : priority == 2 ? 'Medium' : 'Low';
                        return CheckboxListTile(
                          title: Text('($romanNumeral) $text'),
                          value: redoProvider.selectedPriorityFilters.contains(priority),
                          activeColor: widget.primaryColor,
                          onChanged: (selected) {
                            redoProvider.togglePriorityFilter(priority);
                          },
                        );
                      }),
                    ],
                  ),
                  ExpansionTile(
                    initiallyExpanded: _isSortExpanded,
                    title: const Text(
                      'Sort By',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: Icon(
                      _isSortExpanded ? Icons.close : Icons.expand_more,
                      color: widget.primaryColor,
                    ),
                    onExpansionChanged: (expanded) =>
                        setState(() => _isSortExpanded = expanded),
                    children: [
                      RadioListTile<String>(
                        title: const Text('Manual Sort'),
                        value: 'userSort',
                        groupValue: redoProvider.sortBy,
                        activeColor: widget.primaryColor,
                        onChanged: (value) {
                          if (value != null) redoProvider.setSortBy(value);
                        },
                      ),
                      RadioListTile<String>(
                        title: const Text('Creation Date'),
                        value: 'createdAt',
                        groupValue: redoProvider.sortBy,
                        activeColor: widget.primaryColor,
                        onChanged: (value) {
                          if (value != null) redoProvider.setSortBy(value);
                        },
                      ),
                      RadioListTile<String>(
                        title: const Text('Priority (High to Low)'),
                        value: 'priorityDesc',
                        groupValue: redoProvider.sortBy,
                        activeColor: widget.primaryColor,
                        onChanged: (value) {
                          if (value != null) redoProvider.setSortBy(value);
                        },
                      ),
                      RadioListTile<String>(
                        title: const Text('Priority (Low to High)'),
                        value: 'priorityAsc',
                        groupValue: redoProvider.sortBy,
                        activeColor: widget.primaryColor,
                        onChanged: (value) {
                          if (value != null) redoProvider.setSortBy(value);
                        },
                      ),
                      RadioListTile<String>(
                        title: const Text('Streak Count (High to Low)'),
                        value: 'streakDesc',
                        groupValue: redoProvider.sortBy,
                        activeColor: widget.primaryColor,
                        onChanged: (value) {
                          if (value != null) redoProvider.setSortBy(value);
                        },
                      ),
                      RadioListTile<String>(
                        title: const Text('Streak Count (Low to High)'),
                        value: 'streakAsc',
                        groupValue: redoProvider.sortBy,
                        activeColor: widget.primaryColor,
                        onChanged: (value) {
                          if (value != null) redoProvider.setSortBy(value);
                        },
                      ),
                    ],
                  ),
                  CheckboxListTile(
                    title: const Text('Show Completed'),
                    value: redoProvider.showCompleted,
                    activeColor: widget.primaryColor,
                    onChanged: (value) {
                      redoProvider.toggleShowCompleted();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await SoundUtils.playTapSound();
          _showAddRedoBottomSheet();
        },
        backgroundColor: widget.primaryColor,
        tooltip: 'Add new redo',
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        bottom: true,
        child: Column(
          children: [
            // Banner Ad Container with smooth transition
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: _isBannerAdLoaded && _bannerAd != null
                  ? Container(
                      width: double.infinity,
                      height: _bannerAd!.size.height.toDouble(),
                      color: Colors.transparent,
                      alignment: Alignment.center,
                      child: AdWidget(ad: _bannerAd!),
                    )
                  : const SizedBox.shrink(),
            ),
            Expanded(
              child: GradientBackground(
                primaryColor: widget.primaryColor,
                child: groupedRedos.values.every((list) => list.isEmpty)
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'No results found',
                            style: TextStyle(fontSize: 18, color: Colors.black54),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: verticalPadding,
                      ).copyWith(
                        bottom: 80.0,
                      ),
                      children: groupedRedos.entries.map((entry) {
                        final period = entry.key;
                        final redos = entry.value;
                        if (redos.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                              child: Text(
                                period.listDisplayName,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            HoldToReorderList(
                              onReorder: (oldIndex, newIndex, period) {
                                Provider.of<RedoProvider>(context, listen: false)
                                    .reorderRedos(oldIndex, newIndex, period);
                              },
                              period: period,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              children: [
                                for (final redo in redos)
                                  KeyedSubtree(
                                    key: Key(redo.id),
                                    child: TaskCard(
                                      redo: redo,
                                      onToggle: () => _toggleRedo(redo.id),
                                      onDelete: () => _confirmDelete(redo.id),
                                      onEdit: (newTitle, newPeriod, newPriority, {enableStreak = false}) => 
                                        _editRedo(redo.id, newTitle, newPeriod, newPriority, enableStreak: enableStreak),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        );
                      }).toList(),
                    ),
            ),
          ),
        ],
      ),
    )
    );
  }


}
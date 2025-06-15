import 'package:flutter/material.dart';
import '../models/redo.dart';
import '../widgets/gradient_background.dart';

class InfoPage extends StatelessWidget {
  final Color primaryColor;
  const InfoPage({
    super.key,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: const Text(
          'Info',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: GradientBackground(
        primaryColor: primaryColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                label: 'Task Periods explanation card',
                child: Card(
                  elevation: 4.0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              primaryColor,
                              Color.lerp(primaryColor, Colors.white, 0.8)!,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12.0),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.timer, color: Colors.white, size: 28.0),
                            const SizedBox(width: 8.0),
                            const Text(
                              'Task Periods',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Periods determine how often tasks reset to incomplete status:',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 16.0,
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            ...TimePeriod.values.map((period) {
                              final periodName = period == TimePeriod.none
                                  ? 'Todo'
                                  : period.toString().split('.').last;
                              String description;
                              if (period == TimePeriod.daily) {
                                description =
                                'Resets daily at the set start time.';
                              } else if (period == TimePeriod.weekly) {
                                description =
                                'Resets weekly at midnight on the set start day.';
                              } else if (period == TimePeriod.monthly) {
                                description =
                                'Resets monthly at midnight on the 1st.';
                              } else if (period == TimePeriod.quarterly) {
                                description =
                                'Resets quarterly at midnight on January 1st, April 1st, July 1st, and October 1st.';
                              } else if (period == TimePeriod.halfYearly) {
                                description =
                                'Resets every six months at midnight on January 1st and July 1st.';
                              } else if (period == TimePeriod.yearly) {
                                description =
                                'Resets annually at midnight on January 1st.';
                              } else {
                                description =
                                'One-time tasks that do not reset automatically.';
                              }
                              return Padding(
                                padding:
                                const EdgeInsets.only(bottom: 8.0),
                                child: Semantics(
                                  label:
                                  '$periodName period: $description',
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Text('• ',
                                          style: TextStyle(fontSize: 16.0)),
                                      Expanded(
                                        child: Text(
                                          '${periodName[0].toUpperCase()}${periodName.substring(1)}: $description',
                                          style: const TextStyle(
                                            color: Colors.black87,
                                            fontSize: 16.0,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              Semantics(
                label: 'Task Priorities explanation card',
                child: Card(
                  elevation: 4.0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              primaryColor,
                              Color.lerp(primaryColor, Colors.white, 0.8)!,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12.0),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.signal_cellular_alt,
                                color: Colors.white, size: 28.0),
                            const SizedBox(width: 8.0),
                            const Text(
                              'Task Priorities',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Priorities help you organize tasks by importance. Colors are shown when enabled in settings:',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 16.0,
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            Semantics(
                              label:
                              '(I) High priority: Most urgent tasks, shown in red.',
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text('• ',
                                      style:
                                      TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      '(I) High: Most urgent tasks, shown in red.',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            Semantics(
                              label:
                              '(II) Medium priority: Important tasks, shown in green.',
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text('• ',
                                      style:
                                      TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      '(II) Medium: Important tasks, shown in green.',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            Semantics(
                              label:
                              '(III) Low priority: Less urgent tasks, shown in blue.',
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text('• ',
                                      style:
                                      TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      '(III) Low: Less urgent tasks, shown in blue.',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              Semantics(
                label: 'Streaks and Milestones explanation card',
                child: Card(
                  elevation: 4.0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              primaryColor,
                              Color.lerp(primaryColor, Colors.white, 0.8)!,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12.0),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.bolt,
                                color: Colors.white, size: 28.0),
                            const SizedBox(width: 8.0),
                            const Text(
                              'Streaks & Milestones',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Streaks track consecutive task completions. Enable streaks when creating or editing a task. Missing a period resets the streak. Reach milestones to unlock new badges:',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 16.0,
                              ),
                            ),
                            const SizedBox(height: 16.0),
                            const Text(
                              'Daily Tasks:',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            Semantics(
                              label: 'Bolt badge at 3 completions',
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• ', style: TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Bolt: 3 days',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label: 'Star badge at 7 completions',
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• ', style: TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Star: 7 days',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label: 'Habit Badge at 21 completions',
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• ', style: TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Habit Badge: 21 days (Key milestone for building habits)',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label: 'Star Badge at 90 completions',
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• ', style: TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Star Badge: 90 days (Habits become second nature)',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label: 'Fire Badge at 254 completions',
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• ', style: TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Fire Badge: 254 days (Major milestone for rock-solid habits)',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label: 'Medal badge at 365 completions',
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• ', style: TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Medal: 365 days',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label: 'Trophy badge at 1000 completions',
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• ', style: TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Trophy: 1000 days',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16.0),
                            const Text(
                              'Non-Daily Tasks:',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            Semantics(
                              label:
                              'Refresh badge at 0-2 completions',
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text('• ',
                                      style:
                                      TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Refresh: 0-2 times',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label: 'Bolt badge at 3 completions',
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text('• ',
                                      style:
                                      TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Bolt: 3 times',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label: 'Star badge at 5 completions',
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text('• ',
                                      style:
                                      TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Star: 5 times',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label:
                              'Three Star badge at 10 completions',
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text('• ',
                                      style:
                                      TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Three Star: 10 times',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label:
                              'Shield badge at 20 completions',
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text('• ',
                                      style:
                                      TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Shield: 20 times',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label:
                              'Fire badge at 50 completions',
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text('• ',
                                      style:
                                      TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Fire: 50 times',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Semantics(
                              label:
                              'Heart badge at 100 completions',
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text('• ',
                                      style:
                                      TextStyle(fontSize: 16.0)),
                                  Expanded(
                                    child: Text(
                                      'Heart: 100 times',
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              Semantics(
                label: 'Ads Policy explanation card',
                child: Card(
                  elevation: 4.0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              primaryColor,
                              Color.lerp(primaryColor, Colors.white, 0.8)!,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12.0),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.motion_photos_auto,
                                color: Colors.white, size: 28.0),
                            const SizedBox(width: 8.0),
                            const Text(
                              'Ads Policy',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Ads help us maintain and develop this app while keeping it free. You\'ll see just one daily interstitial ad and a small banner.',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 16.0,
                              ),
                            ),
                            SizedBox(height: 8.0),
                            Text(
                              'Interstitial ads appear once per day, 5 seconds after opening the app. These ads are disabled for your first three uses.',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 16.0,
                              ),
                            ),
                            SizedBox(height: 8.0),
                            Text(
                              'A small banner ad is always visible at the top of the screen. For an ad-free experience, upgrade to Pro anytime in the app settings.',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 16.0,
                              ),
                            ),
                            SizedBox(height: 8.0),
                            Text(
                              'Thank you for supporting us by allowing ads to show! Your understanding helps keep the app free.',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 16.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

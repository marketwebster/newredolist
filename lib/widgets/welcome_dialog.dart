import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WelcomeDialog extends StatefulWidget {
  static const String _prefKey = 'welcomeDialogShown';
  final bool initialDontShowAgain;
  
  const WelcomeDialog({
    super.key,
    required this.initialDontShowAgain,
  });

  static Future<bool> shouldShowDialog() => _WelcomeDialogState.shouldShowDialog();

  static Future<void> show(BuildContext context) async {
    try {
      final shouldShow = await shouldShowDialog();
      if (!shouldShow || !context.mounted) return;
      
      // Load preference before showing dialog
      final prefs = await SharedPreferences.getInstance();
      final dontShowAgain = prefs.getBool(WelcomeDialog._prefKey) ?? false;
      
      if (context.mounted) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => WelcomeDialog(initialDontShowAgain: dontShowAgain),
        );
      }
    } catch (e) {
      debugPrint('Error showing welcome dialog: $e');
      // Optionally show error to user
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load welcome dialog')),
        );
      }
    }
  }

  @override
  State<WelcomeDialog> createState() => _WelcomeDialogState();
}

class _WelcomeDialogState extends State<WelcomeDialog> {
  late bool _dontShowAgain;

  @override
  void initState() {
    super.initState();
    _dontShowAgain = widget.initialDontShowAgain;
  }

  static Future<bool> shouldShowDialog() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return !(prefs.getBool(WelcomeDialog._prefKey) ?? false);
    } catch (e) {
      debugPrint('Error checking if welcome dialog should show: $e');
      return true; // Default to showing dialog on error
    }
  }

  Future<void> _setDialogShown() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final success = await prefs.setBool(WelcomeDialog._prefKey, true);
      if (!success && mounted) {
        throw Exception('Failed to save preference');
      }
    } catch (e) {
      debugPrint('Error saving dialog preference: $e');
      rethrow;
    }
  }



  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      title: const Text(
        'Welcome to Redo List!',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            // App icon with error handling
            Center(
              child: Image.asset(
                'assets/images/app_icon.png',
                height: 100,
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('Error loading app icon: $error');
                  return Icon(
                    Icons.check_circle_outline,
                    size: 100,
                    color: theme.colorScheme.primary,
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            // Feature 1
            _buildSectionTitle('🔄 Flexible Task Management', theme),
            _buildBulletPoint('Tasks that have different user selected reset periods.', theme),
            _buildBulletPoint('Simple todo list functionality included.', theme),
            const SizedBox(height: 16),
            // Feature 2
            _buildSectionTitle('⚡ Build New Habits', theme),
            _buildBulletPoint('Enable streaks to track your progress.', theme),
            _buildBulletPoint('Earn new badges for hitting milestones.', theme),
            const SizedBox(height: 16),
            // Feature 3
            _buildSectionTitle('🎨 Customize Your View', theme),
            _buildBulletPoint('Personalizable task display.', theme),
            _buildBulletPoint('Swipe to edit/delete & hold to reorder.', theme),
            const SizedBox(height: 16),
            // Feature 4
            _buildSectionTitle('📤 Share & Organize', theme),
            _buildBulletPoint('Export your custom views.', theme),
            _buildBulletPoint('Perfect for work and personal use.', theme),
          ],
        ),
      ),
      actions: [
        CheckboxListTile(
          title: const Text('Don\'t show this again'),
          value: _dontShowAgain,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: const EdgeInsets.only(left: 8, right: 24),
          onChanged: (value) async {
            final newValue = value ?? false;
            setState(() {
              _dontShowAgain = newValue;
            });
            
            if (newValue) {
              try {
                await _setDialogShown();
              } catch (e) {
                // Revert checkbox state on error
                if (mounted) {
                  setState(() {
                    _dontShowAgain = false;
                  });
                }
                // Show error to user
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Failed to save preference'),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                }
              }
            }
          },
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Get Started'),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 4.0),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(fontSize: 16, color: theme.colorScheme.primary, height: 1.4),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, height: 1.4, color: theme.colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }


}

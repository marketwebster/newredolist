import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import '../models/redo.dart';
import '../services/settings_service.dart';
import 'task_form.dart';
import 'streak_badge.dart';
import 'bottom_sheet_header.dart';

class TaskCard extends StatelessWidget {
  final Redo redo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final void Function(String, TimePeriod, int, {bool enableStreak}) onEdit;

  const TaskCard({
    super.key,
    required this.redo,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  void _showEditDialog(BuildContext context) {
    final TextEditingController titleController = TextEditingController(text: redo.title);
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    TimePeriod selectedPeriod = redo.period;
    int selectedPriority = redo.priority;
    bool enableStreak = redo.enableStreak;
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return GradientBottomSheet(
          title: 'Edit Task',
          primaryColor: theme.primaryColor,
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
                    const SizedBox(height: 24.0),
                    TaskForm(
                      controller: titleController,
                      selectedPeriod: selectedPeriod,
                      formKey: formKey,
                      onPeriodChanged: (value) {
                        selectedPeriod = value;
                        if (value == TimePeriod.none) {
                          enableStreak = false;
                        }
                      },
                      onPriorityChanged: (value) {
                        selectedPriority = value;
                      },
                      onAdd: (bool newEnableStreak) {
                        if (formKey.currentState!.validate()) {
                          onEdit(
                            titleController.text,
                            selectedPeriod,
                            selectedPriority,
                            enableStreak: newEnableStreak,
                          );
                          Navigator.pop(context);
                        }
                      },
                      textColor: Colors.black87,
                      showAddButton: true,
                      priority: selectedPriority,
                      enableStreak: enableStreak,
                      isEditMode: true,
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

  @override
  Widget build(BuildContext context) {
    final settingsService = Provider.of<SettingsService>(context);

    Color? getPriorityColor(int priority) {
      if (!settingsService.enablePriorityColors) return Colors.white;
      switch (priority) {
        case 1:
          return Colors.red[100];
        case 2:
          return Colors.green[100];
        case 3:
          return Colors.blue[100];
        default:
          return Colors.white;
      }
    }

    return Semantics(
      label: 'Task: ${redo.title}, Priority: ${redo.priority}, '
          'Completed: ${redo.isCompleted ? 'Yes' : 'No'}, '
          'Streak: ${redo.enableStreak ? redo.streakCount : 'Disabled'}',
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        color: getPriorityColor(redo.priority),
        elevation: redo.isCompleted ? 0.5 : 2,
        child: Slidable(
          key: ValueKey(redo.id),
          startActionPane: ActionPane(
            motion: const ScrollMotion(),
            children: [
              SlidableAction(
                onPressed: (_) => _showEditDialog(context),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                icon: Icons.edit,
                label: 'Edit',
              ),
            ],
          ),
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            children: [
              SlidableAction(
                onPressed: (_) => onDelete(),
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                icon: Icons.delete,
                label: 'Delete',
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Checkbox(
                  value: redo.isCompleted,
                  onChanged: (_) => onToggle(),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    redo.title,
                    style: TextStyle(
                      fontSize: 16,
                      decoration: redo.isCompleted ? TextDecoration.lineThrough : null,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 60,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (redo.enableStreak) 
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4.0),
                          child: StreakBadge(redo: redo),
                        ),
                      Consumer<SettingsService>(
                        builder: (context, settingsService, child) {
                          if (!settingsService.enablePriorityNumbers) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            redo.priority == 1
                                ? 'I'
                                : redo.priority == 2
                                ? 'II'
                                : 'III',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

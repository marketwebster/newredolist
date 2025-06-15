import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/redo.dart';
import '../providers/redo_provider.dart';
import 'task_card.dart';
import 'task_form.dart';
import 'hold_to_reorder_list.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  TaskListScreenState createState() => TaskListScreenState();
}

class TaskListScreenState extends State<TaskListScreen> {
  void _showAddTaskDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    TimePeriod selectedPeriod = TimePeriod.daily;
    int selectedPriority = 3;
    bool enableStreak = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                Color.lerp(Theme.of(context).primaryColor, Colors.white, 0.8)!,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16.0,
              right: 16.0,
              top: 16.0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Add Redo',
                  style: TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16.0),
                TaskForm(
                  controller: controller,
                  selectedPeriod: selectedPeriod,
                  formKey: formKey,
                  onPeriodChanged: (value) {
                    setState(() {
                      selectedPeriod = value;
                      if (value == TimePeriod.none) {
                        enableStreak = false;
                      }
                    });
                  },
                  onPriorityChanged: (value) {
                    setState(() {
                      selectedPriority = value;
                    });
                  },
                  onAdd: (newEnableStreak) {
                    if (formKey.currentState!.validate()) {
                      context.read<RedoProvider>().addRedo(
                        controller.text,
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
                ),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final redoProvider = context.watch<RedoProvider>();
    final groupedRedos = redoProvider.groupRedosByPeriod();

    return Scaffold(
      appBar: AppBar(
        title: const Text('RedoList'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: () => Navigator.pushNamed(context, '/info'),
          ),
        ],
      ),
      body: ListView(
        children: TimePeriod.values.map((period) {
          final redos = groupedRedos[period] ?? [];
          if (redos.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  period.displayName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              HoldToReorderList(
                period: period,
                onReorder: (oldIndex, newIndex, _) {
                  redoProvider.reorderRedos(oldIndex, newIndex, period);
                },
                children: redos.map((redo) {
                  return TaskCard(
                    key: ValueKey(redo.id),
                    redo: redo,
                    onToggle: () => redoProvider.toggleRedo(redo.id, context),
                    onDelete: () async {
                      final deletedRedo = await redoProvider.deleteRedo(redo.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Deleted "${redo.title}"'),
                            duration: const Duration(seconds: 3),
                            action: SnackBarAction(
                              label: 'Undo',
                              onPressed: () =>
                                  redoProvider.undoDelete(deletedRedo),
                            ),
                          ),
                        );
                      }
                    },
                    onEdit: (title, period, priority, {enableStreak = false}) {
                      redoProvider.editRedo(
                        redo.id,
                        title,
                        period,
                        priority,
                        enableStreak: enableStreak,
                      );
                    },
                  );
                }).toList(),
              ),
            ],
          );
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        tooltip: 'Add Redo',
        child: const Icon(Icons.add),
      ),
    );
  }
}
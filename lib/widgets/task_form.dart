import 'package:flutter/material.dart';
import '../models/redo.dart';

class TaskForm extends StatefulWidget {
  final TextEditingController controller;
  final TimePeriod selectedPeriod;
  final GlobalKey<FormState> formKey;
  final Function(TimePeriod) onPeriodChanged;
  final Function(int) onPriorityChanged;
  final Function(bool) onAdd;
  final Color textColor;
  final bool showAddButton;
  final int priority;
  final bool enableStreak;
  final bool isEditMode;

  const TaskForm({
    super.key,
    required this.controller,
    required this.selectedPeriod,
    required this.formKey,
    required this.onPeriodChanged,
    required this.onPriorityChanged,
    required this.onAdd,
    required this.textColor,
    this.showAddButton = true,
    this.priority = 2,
    this.enableStreak = false,
    this.isEditMode = false,
  });

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  bool _enableStreak = false;
  bool _isTodo = false;

  @override
  void initState() {
    super.initState();
    _enableStreak = widget.enableStreak;
    _isTodo = widget.selectedPeriod == TimePeriod.none;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: widget.formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: widget.controller,
              maxLength: 52,
              decoration: InputDecoration(
                labelText: 'Task Title',
                labelStyle: TextStyle(color: widget.textColor),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: widget.textColor.withOpacity(0.5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: widget.textColor),
                ),
                counterText: '',
              ),
              style: TextStyle(color: widget.textColor),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a task title';
                }
                if (value.length > 52) {
                  return 'Title must be 52 characters or less';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Task Type Selector (Todo or Redo)
            Row(
              children: [
                Expanded(
                  child: RadioListTile<bool>(
                    title: Text('Todo', style: TextStyle(color: widget.textColor)),
                    value: true,
                    groupValue: _isTodo,
                    activeColor: widget.textColor,
                    onChanged: (value) {
                      if (value == true) {
                        setState(() {
                          _isTodo = true;
                          _enableStreak = false; // Disable streak for Todo
                        });
                        widget.onPeriodChanged(TimePeriod.none);
                      }
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<bool>(
                    title: Text('Redo', style: TextStyle(color: widget.textColor)),
                    value: false,
                    groupValue: _isTodo,
                    activeColor: widget.textColor,
                    onChanged: (value) {
                      if (value == false) {
                        setState(() {
                          _isTodo = false;
                          // Set a default period if switching from Todo to Redo
                          if (widget.selectedPeriod == TimePeriod.none) {
                            widget.onPeriodChanged(TimePeriod.daily);
                          }
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Only show period dropdown if it's a Redo (not a Todo)
            if (!_isTodo)
              DropdownButtonFormField<TimePeriod>(
                value: widget.selectedPeriod == TimePeriod.none ? TimePeriod.daily : widget.selectedPeriod,
                decoration: InputDecoration(
                  labelText: 'Period',
                  labelStyle: TextStyle(color: widget.textColor),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: widget.textColor.withOpacity(0.5)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: widget.textColor),
                  ),
                ),
                dropdownColor: Colors.white,
                style: TextStyle(color: widget.textColor),
                items: [
                  for (final period in TimePeriod.values.where((p) => p != TimePeriod.none))
                    DropdownMenuItem(
                      value: period,
                      child: Text(period.displayName),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    widget.onPeriodChanged(value);
                  }
                },
              ),
            
            const SizedBox(height: 16),
            
            // Priority dropdown for both Todo and Redo
            DropdownButtonFormField<int>(
              value: widget.priority,
              decoration: InputDecoration(
                labelText: 'Priority',
                labelStyle: TextStyle(color: widget.textColor),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: widget.textColor.withOpacity(0.5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: widget.textColor),
                ),
              ),
              dropdownColor: Colors.white,
              style: TextStyle(color: widget.textColor),
              items: [
                DropdownMenuItem(
                  value: 1,
                  child: Text('High (I)'),
                ),
                DropdownMenuItem(
                  value: 2,
                  child: Text('Medium (II)'),
                ),
                DropdownMenuItem(
                  value: 3,
                  child: Text('Low (III)'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  widget.onPriorityChanged(value);
                }
              },
            ),
            
            const SizedBox(height: 16),
            
            // Only show the streak option if it's a Redo (not a Todo)
            if (!_isTodo)
              Row(
                children: [
                  Checkbox(
                    value: _enableStreak,
                    onChanged: (value) {
                      setState(() {
                        _enableStreak = value ?? false;
                      });
                    },
                    activeColor: widget.textColor,
                  ),
                  Text(
                    'Enable Streak',
                    style: TextStyle(color: widget.textColor),
                  ),
                ],
              ),
            
            if (widget.showAddButton) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  widget.onAdd(_enableStreak);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: Semantics(
                  label: widget.isEditMode 
                      ? (_isTodo ? 'Edit todo' : 'Edit redo') 
                      : (_isTodo ? 'Add todo' : 'Add redo'),
                  child: Text(widget.isEditMode 
                      ? 'Edit' 
                      : (_isTodo ? 'Add Todo' : 'Add Redo')),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

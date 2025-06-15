import 'package:flutter/material.dart';
import '../models/redo.dart';

class PeriodFilter extends StatelessWidget {
final TimePeriod selectedPeriod;
final Function(TimePeriod) onPeriodSelected;

const PeriodFilter({
super.key,
required this.selectedPeriod,
required this.onPeriodSelected,
});

@override
Widget build(BuildContext context) {
return PopupMenuButton<TimePeriod>(
initialValue: selectedPeriod,
onSelected: onPeriodSelected,
itemBuilder: (BuildContext context) => <PopupMenuEntry<TimePeriod>>[
const PopupMenuItem<TimePeriod>(
value: TimePeriod.none,
child: Text('None'),
),
const PopupMenuItem<TimePeriod>(
value: TimePeriod.daily,
child: Text('Daily'),
),
const PopupMenuItem<TimePeriod>(
value: TimePeriod.weekly,
child: Text('Weekly'),
),
const PopupMenuItem<TimePeriod>(
value: TimePeriod.monthly,
child: Text('Monthly'),
),
const PopupMenuItem<TimePeriod>(
value: TimePeriod.quarterly,
child: Text('Quarterly'),
),
const PopupMenuItem<TimePeriod>(
value: TimePeriod.halfYearly,
child: Text('Half-Yearly'),
),
const PopupMenuItem<TimePeriod>(
value: TimePeriod.yearly,
child: Text('Yearly'),
),
],
child: Row(
mainAxisSize: MainAxisSize.min,
children: [
Text(
selectedPeriod.displayName,
style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
),
const SizedBox(width: 4),
Icon(
Icons.arrow_drop_down,
color: Theme.of(context).colorScheme.onSurface,
),
],
),
);
}
}
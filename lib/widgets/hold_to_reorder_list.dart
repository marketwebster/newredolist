import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/redo.dart';

class HoldToReorderList extends StatefulWidget {
  final List<Widget> children;
  final Function(int, int, TimePeriod) onReorder;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final TimePeriod period;

  const HoldToReorderList({
    super.key,
    required this.children,
    required this.onReorder,
    required this.period,
    this.shrinkWrap = false,
    this.physics,
  });

  @override
  State<HoldToReorderList> createState() => _HoldToReorderListState();
}

class _HoldToReorderListState extends State<HoldToReorderList> {
  bool _isReordering = false;
  static const _holdDuration = Duration(milliseconds: 300);
  int? _dragStartIndex;
  late List<Widget> _items;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.children);
  }

  @override
  void didUpdateWidget(HoldToReorderList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.children != widget.children) {
      _items = List.from(widget.children);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics ?? const AlwaysScrollableScrollPhysics(),
      itemCount: _items.length,
      onReorderStart: (index) {
        _dragStartIndex = index;
        Future.delayed(_holdDuration, () {
          if (_dragStartIndex == index && mounted) {
            setState(() {
              _isReordering = true;
            });
            HapticFeedback.mediumImpact();
          }
        });
      },
      onReorderEnd: (index) {
        _dragStartIndex = null;
        if (mounted) {
          setState(() {
            _isReordering = false;
          });
        }
      },
      onReorder: (oldIndex, newIndex) {
        if (oldIndex < newIndex) {
          newIndex -= 1;
        }
        if (oldIndex != newIndex) {
          setState(() {
            final item = _items.removeAt(oldIndex);
            _items.insert(newIndex, item);
          });
          // Call the callback with the original indices
          widget.onReorder(oldIndex, newIndex, widget.period);
        }
      },
      itemBuilder: (context, index) {
        return AnimatedContainer(
          key: ValueKey('${_items[index].key}-$index'),
          duration: const Duration(milliseconds: 200),
          transform: _isReordering && _dragStartIndex == index
              ? (Matrix4.identity()..scale(1.05))
              : Matrix4.identity(),
          child: _items[index],
        );
      },
    );
  }
} 
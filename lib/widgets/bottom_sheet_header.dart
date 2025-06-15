import 'package:flutter/material.dart';

class BottomSheetHeader extends StatelessWidget {
  final String title;
  final Color backgroundColor;
  final VoidCallback? onClose;

  const BottomSheetHeader({
    super.key,
    required this.title,
    required this.backgroundColor,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (onClose != null)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: onClose,
            ),
        ],
      ),
    );
  }
}

class GradientBottomSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final Color primaryColor;
  final bool showCloseButton;

  const GradientBottomSheet({
    super.key,
    required this.title,
    required this.child,
    required this.primaryColor,
    this.showCloseButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final lightVariant = Color.lerp(primaryColor, Colors.white, 0.8)!;
    
    return Container(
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
          BottomSheetHeader(
            title: title,
            backgroundColor: primaryColor,
            onClose: showCloseButton ? () => Navigator.pop(context) : null,
          ),
          child,
        ],
      ),
    );
  }
}

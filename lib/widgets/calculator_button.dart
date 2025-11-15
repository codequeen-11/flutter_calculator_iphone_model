import 'package:flutter/material.dart';

class CalculatorButton extends StatelessWidget {
  final String? label;
  final Widget? labelWidget;
  final Color bgColor;
  final Color textColor;
  final VoidCallback onTap;

  const CalculatorButton({
    super.key,
    this.label,
    this.labelWidget,
    required this.bgColor,
    required this.textColor,
    required this.onTap,
  }) : assert(label != null || labelWidget != null);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6.0),
      child: AspectRatio(
        aspectRatio: 1,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: bgColor,
            shape: const CircleBorder(),
            padding: EdgeInsets.zero,
            elevation: 2,
          ),
          child: Center(
            child: labelWidget ??
                Text(
                  label!,
                  style: TextStyle(fontSize: 28, color: textColor),
                ),
          ),
        ),
      ),
    );
  }
}

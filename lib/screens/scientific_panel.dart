import 'package:flutter/material.dart';
import '../widgets/calculator_button.dart';

class ScientificPanel extends StatelessWidget {
  final void Function(String) onTap;
  final VoidCallback onBack;

  const ScientificPanel({
    super.key,
    required this.onTap,
    required this.onBack,
  });

  Widget btn(String label, {Color? bg}) => Expanded(
    child: CalculatorButton(
      label: label,
      bgColor: bg ?? Colors.grey.shade700,
      textColor: Colors.white,
      onTap: () => onTap(label),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // top: back + trig
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: ElevatedButton(
                  onPressed: onBack,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                ),
              ),
            ),
            btn('sin'),
            btn('cos'),
            btn('tan'),
          ],
        ),

        Row(children: [btn('π'), btn('e'), btn('('), btn(')')]),

        Row(children: [btn('log'), btn('ln'), btn('√'), btn('xʸ')]),

        Row(children: [btn('x²'), btn('x³'), btn('x!'), btn('¹/x')]),

        Row(children: [btn('sinh'), btn('cosh'), btn('tanh'), btn('Rand')]),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../widgets/calculator_button.dart';

class StandardPad extends StatelessWidget {
  final void Function(String) onTap;
  final bool isACMode; // true => show 'AC', false => show '⌫' handled by parent
  final String acLabel; // 'AC' or '⌫'
  final Color operatorColor;

  const StandardPad({
    super.key,
    required this.onTap,
    required this.isACMode,
    required this.acLabel,
    this.operatorColor = Colors.orange,
  });

  @override
  Widget build(BuildContext context) {
    Widget op(String l) => CalculatorButton(
      label: l,
      bgColor: operatorColor,
      textColor: Colors.white,
      onTap: () => onTap(l),
    );

    Widget num(String l) => CalculatorButton(
      label: l,
      bgColor: Colors.grey.shade800,
      textColor: Colors.white,
      onTap: () => onTap(l),
    );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CalculatorButton(
                label: acLabel,
                bgColor: Colors.grey.shade700,
                textColor: Colors.white,
                onTap: () => onTap(acLabel),
              ),
            ),
            Expanded(child: CalculatorButton(label: '+/-', bgColor: Colors.grey.shade700, textColor: Colors.white, onTap: () => onTap('+/-'))),
            Expanded(child: CalculatorButton(label: '%', bgColor: Colors.grey.shade700, textColor: Colors.white, onTap: () => onTap('%'))),
            Expanded(child: op('÷')),
          ],
        ),
        Row(children: [for (var l in ['7','8','9']) Expanded(child: num(l)), Expanded(child: op('×'))]),
        Row(children: [for (var l in ['4','5','6']) Expanded(child: num(l)), Expanded(child: op('−'))]),
        Row(children: [for (var l in ['1','2','3']) Expanded(child: num(l)), Expanded(child: op('+'))]),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: CalculatorButton(
                label: '0',
                bgColor: Colors.grey.shade800,
                textColor: Colors.white,
                onTap: () => onTap('0'),
              ),
            ),
            Expanded(child: CalculatorButton(label: '.', bgColor: Colors.grey.shade800, textColor: Colors.white, onTap: () => onTap('.'))),
            Expanded(child: op('=')),
          ],
        ),
      ],
    );
  }
}

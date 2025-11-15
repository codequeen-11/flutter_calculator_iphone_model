import 'package:flutter/material.dart';
import '../utils/calculator_logic.dart';
import 'standard_pad.dart';
import 'scientific_panel.dart';
import '../widgets/history_panel.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorLogic logic = CalculatorLogic();
  bool showScientific = false;

  // AnimatedSwitcher needs a key change to trigger transition; we use ValueKey on the child widget.
  void _toggleScientific() => setState(() => showScientific = !showScientific);

  void _openHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      isScrollControlled: true,
      builder: (ctx) {
        return HistoryPanel(
          history: logic.history,
          onClear: () {
            setState(() => logic.clearHistory());
            Navigator.of(ctx).pop();
          },
        );
      },
    );
  }

  void _onPadTap(String label) {
    setState(() {
      if (label == 'AC') {
        logic.clearAll();
      } else if (label == '⌫') {
        logic.delete();
      } else if (label == '=') {
        logic.evaluate();
      } else if (_isScientificLabel(label)) {
        logic.handleScientific(label);
      } else {
        // handle +/- and percent at basic level
        if (label == '+/-') {
          if (logic.expression.startsWith('-')) {
            logic.set(logic.expression.substring(1));
          } else {
            logic.set('-' + logic.expression);
          }
        } else if (label == '%') {
          final val = double.tryParse(logic.expression.isEmpty ? logic.result : logic.expression) ?? 0.0;
          logic.set((val / 100).toString());
        } else {
          logic.append(label);
        }
      }
    });
  }

  bool _isScientificLabel(String l) {
    const sci = {'sin','cos','tan','ln','log','sinh','cosh','tanh','π','e','√','xʸ','x²','x³','x!','¹/x','Rand'};
    return sci.contains(l);
  }

  @override
  Widget build(BuildContext context) {
    final displayTop = logic.expression.isEmpty ? '' : logic.expression;
    final displayBig = logic.expression.isEmpty ? logic.result : logic.expression;

    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // top bar: history & toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.history),
                    onPressed: _openHistory,
                  ),
                  IconButton(
                    icon: Icon(showScientific ? Icons.keyboard : Icons.auto_awesome),
                    onPressed: _toggleScientific,
                  ),
                ],
              ),

              // display area
              Container(
                height: 140,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      displayTop,
                      style: const TextStyle(color: Colors.white70, fontSize: 26),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        displayBig,
                        style: const TextStyle(fontSize: 72, color: Colors.white, fontWeight: FontWeight.w400),
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Animated area: Standard <-> Scientific (AnimatedSwitcher with custom transition)
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, anim) {
                    final inAnim = Tween<Offset>(begin: const Offset(1,0), end: Offset.zero).animate(anim);
                    final outAnim = Tween<Offset>(begin: Offset.zero, end: const Offset(-1,0)).animate(anim);
                    if (child.key == const ValueKey('scientific')) {
                      return ClipRect(
                        child: SlideTransition(position: inAnim, child: child),
                      );
                    } else {
                      return ClipRect(
                        child: SlideTransition(position: inAnim, child: child),
                      );
                    }
                  },
                  child: showScientific
                      ? SingleChildScrollView(
                    key: const ValueKey('scientific'),
                    child: ScientificPanel(
                      onTap: _onPadTap,
                      onBack: _toggleScientific,
                    ),
                  )
                      : StandardPad(
                    key: const ValueKey('standard'),
                    onTap: _onPadTap,
                    isACMode: logic.isInputEmpty,
                    acLabel: logic.isInputEmpty ? 'AC' : '⌫',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

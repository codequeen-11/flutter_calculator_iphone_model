// import 'package:math_expressions/math_expressions.dart';
//
// class CalculatorLogic {
//   String _expr = '';
//   String _result = '0';
//   final List<Map<String, String>> _history = [];
//
//   String get expression => _expr;
//   String get display => _expr.isEmpty ? _result : _expr;
//   String get result => _result;
//   List<Map<String, String>> get history => List.unmodifiable(_history);
//   bool get isInputEmpty => _expr.isEmpty;
//
//   void clearAll() {
//     _expr = '';
//     _result = '0';
//   }
//
//   void delete() {
//     if (_expr.isNotEmpty) {
//       _expr = _expr.substring(0, _expr.length - 1);
//     }
//     if (_expr.isEmpty) {
//       _result = '0';
//     }
//   }
//
//   void append(String s) {
//     _expr += s;
//   }
//
//   void set(String s) {
//     _expr = s;
//   }
//
//   void evaluate() {
//     if (_expr.trim().isEmpty) return;
//     final original = _expr;
//     try {
//       // Prepare expression: map common UI tokens to math_expressions format
//       String exp = _expr
//           .replaceAll('×', '*')
//           .replaceAll('÷', '/')
//           .replaceAll('−', '-')
//           .replaceAll('π', '3.1415926535897932')
//           .replaceAll('^', '^');
//
//       // math_expressions supports sin/cos/tan/log/sqrt etc.
//       Parser p = Parser();
//       Expression parsed = p.parse(exp);
//       ContextModel cm = ContextModel();
//       final eval = parsed.evaluate(EvaluationType.REAL, cm);
//
//       String out;
//       if (eval is double) {
//         if (eval.isInfinite || eval.isNaN) {
//           out = 'Error';
//         } else if (eval == eval.roundToDouble()) {
//           out = eval.toInt().toString();
//         } else {
//           out = eval.toString();
//         }
//       } else {
//         out = eval.toString();
//       }
//
//       _result = out;
//       _history.insert(0, {'expr': original, 'result': out});
//       _expr = ''; // clear input after evaluate (like iPhone)
//     } catch (e) {
//       _result = 'Error';
//       _expr = '';
//     }
//   }
//
//   // helper for scientific buttons (wrap or append as needed)
//   void handleScientific(String label) {
//     // common mapping
//     switch (label) {
//       case 'sin':
//       case 'cos':
//       case 'tan':
//       case 'ln':
//       case 'log':
//       case 'sinh':
//       case 'cosh':
//       case 'tanh':
//         _expr += '$label(';
//         break;
//       case 'π':
//         _expr += 'π';
//         break;
//       case 'e':
//         _expr += '2.718281828459045';
//         break;
//       case 'x²':
//         _expr += '^2';
//         break;
//       case 'x³':
//         _expr += '^3';
//         break;
//       case 'xʸ':
//         _expr += '^';
//         break;
//       case '√':
//         _expr += 'sqrt(';
//         break;
//       case '¹/x':
//       case '1/x':
//         _expr = '1/($_expr)';
//         break;
//       case 'x!':
//       // naive factorial: replace trailing integer with its factorial
//         final m = RegExp(r'(\d+)$').firstMatch(_expr);
//         if (m != null) {
//           final n = int.parse(m.group(1)!);
//           int f = 1;
//           for (int i = 1; i <= n; i++) f *= i;
//           _expr = _expr.replaceFirst(RegExp(r'(\d+)$'), f.toString());
//         }
//         break;
//       case 'Rand':
//         final r = (DateTime.now().millisecondsSinceEpoch % 1000) / 1000.0;
//         _expr += r.toString();
//         break;
//       default:
//         _expr += label;
//     }
//   }
//
//   void clearHistory() {
//     _history.clear();
//   }
// }
import 'dart:math' as math;
import 'package:math_expressions/math_expressions.dart';

class CalculatorLogic {
  String _expr = '';
  String _result = '0';
  final List<Map<String, String>> _history = [];

  String get expression => _expr;
  String get display => _expr.isEmpty ? _result : _expr;
  String get result => _result;
  List<Map<String, String>> get history => List.unmodifiable(_history);
  bool get isInputEmpty => _expr.isEmpty;

  // Degree → Radian
  double _degToRad(double deg) => deg * math.pi / 180;

  // Radian → Degree
  double _radToDeg(double rad) => rad * 180 / math.pi;

  void clearAll() {
    _expr = '';
    _result = '0';
  }

  void delete() {
    if (_expr.isNotEmpty) {
      _expr = _expr.substring(0, _expr.length - 1);
    }
    if (_expr.isEmpty) {
      _result = '0';
    }
  }

  void append(String s) {
    _expr += s;
  }

  void set(String s) {
    _expr = s;
  }

  //---------------------------------------------------------------------------
  //  ** MAIN EVALUATION WITH DEGREE-BASED TRIGNOMETRY **
  //---------------------------------------------------------------------------

  void evaluate() {
    if (_expr.trim().isEmpty) return;
    final original = _expr;

    try {
      String exp = _expr
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('−', '-')
          .replaceAll('π', math.pi.toString());

      // ---- DEGREE MAPPING ----
      // We convert:
      // sin(x) → sin(x°) → sin(x * π/180)
      // cos(x), tan(x)
      // as well as asin, acos, atan (converted rad → degree)

      exp = exp.replaceAllMapped(
          RegExp(r'sin\(([^)]+)\)'), (m) => 'sin(${_degToRad(double.parse(m[1]!))})');

      exp = exp.replaceAllMapped(
          RegExp(r'cos\(([^)]+)\)'), (m) => 'cos(${_degToRad(double.parse(m[1]!))})');

      exp = exp.replaceAllMapped(
          RegExp(r'tan\(([^)]+)\)'), (m) => 'tan(${_degToRad(double.parse(m[1]!))})');

      // Inverse trig: result should be degrees
      exp = exp.replaceAll('asin', 'arcsin');
      exp = exp.replaceAll('acos', 'arccos');
      exp = exp.replaceAll('atan', 'arctan');

      Parser p = Parser();
      Expression parsed = p.parse(exp);
      ContextModel cm = ContextModel();
      final eval = parsed.evaluate(EvaluationType.REAL, cm);

      double finalResult = eval.toDouble();

      // Convert inverse trig back to DEGREE output
      if (original.contains('asin') ||
          original.contains('acos') ||
          original.contains('atan')) {
        finalResult = _radToDeg(finalResult);
      }

      String out;

      if (finalResult.isInfinite || finalResult.isNaN) {
        out = 'Error';
      } else if (finalResult == finalResult.roundToDouble()) {
        out = finalResult.toInt().toString();
      } else {
        out = finalResult.toString();
      }

      _result = out;
      _history.insert(0, {'expr': original, 'result': out});
      _expr = ''; // Clear after evaluation (iPhone style)
    } catch (e) {
      _result = 'Error';
      _expr = '';
    }
  }

  // SCIENTIFIC BUTTON HANDLER
  void handleScientific(String label) {
    switch (label) {
      case 'sin':
      case 'cos':
      case 'tan':
      case 'asin':
      case 'acos':
      case 'atan':
      case 'ln':
      case 'log':
      case 'sinh':
      case 'cosh':
      case 'tanh':
        _expr += '$label(';
        break;

      case 'π':
        _expr += 'π';
        break;

      case 'e':
        _expr += math.e.toString();
        break;

      case 'x²':
        _expr += '^2';
        break;

      case 'x³':
        _expr += '^3';
        break;

      case 'xʸ':
        _expr += '^';
        break;

      case '√':
        _expr += 'sqrt(';
        break;

      case '1/x':
      case '¹/x':
        _expr = '1/($_expr)';
        break;

      case 'x!':
        final m = RegExp(r'(\d+)$').firstMatch(_expr);
        if (m != null) {
          final n = int.parse(m.group(1)!);
          int f = 1;
          for (int i = 1; i <= n; i++) f *= i;
          _expr = _expr.replaceFirst(RegExp(r'(\d+)$'), f.toString());
        }
        break;

      case 'Rand':
        final r =
            (DateTime.now().millisecondsSinceEpoch % 1000) / 1000.0;
        _expr += r.toString();
        break;

      default:
        _expr += label;
    }
  }

  void clearHistory() {
    _history.clear();
  }
}

// lib/utils/calculator_model.dart
import 'package:flutter/foundation.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalculatorModel extends ChangeNotifier {
  String input = '';
  String output = '0';
  bool isFinal = false;
  bool degMode = true;
  double memory = 0.0;
  final List<String> history = [];
  bool showingScientific = false;

  Future<void> loadPersist() async {
    final p = await SharedPreferences.getInstance();
    memory = p.getDouble('memory') ?? 0.0;
    final h = p.getStringList('history_pro') ?? [];
    history.clear();
    history.addAll(h);
    notifyListeners();
  }

  Future<void> savePersist() async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble('memory', memory);
    await p.setStringList('history_pro', history.take(500).toList());
  }

  String _normalize(String s) {
    var r = s;
    r = r.replaceAll('×', '*').replaceAll('÷', '/');
    r = r.replaceAll('%', '/100');
    r = r.replaceAll('π', '3.141592653589793');
    r = r.replaceAll('e', '2.718281828459045');
    if (degMode) {
      r = r.replaceAll('sin(', 'sin((pi/180)*');
      r = r.replaceAll('cos(', 'cos((pi/180)*');
      r = r.replaceAll('tan(', 'tan((pi/180)*');
    }
    r = r.replaceAll('√', 'sqrt');
    return r;
  }

  void append(String t) {
    isFinal = false;
    if (input.isNotEmpty) {
      final last = input[input.length - 1];
      const ops = ['+', '-', '×', '÷', '^'];
      if (ops.contains(last) && ops.contains(t)) {
        input = input.substring(0, input.length - 1) + t;
      } else {
        input += t;
      }
    } else {
      input += t;
    }
    _tryEval();
    notifyListeners();
  }

  void opAppend(String t) {
    isFinal = false;
    final last = input.isNotEmpty ? input[input.length - 1] : '';
    const ops = ['+', '-', '×', '÷', '^'];
    if (ops.contains(last) && ops.contains(t)) {
      input = input.substring(0, input.length - 1) + t;
    } else {
      input += t;
    }
    _tryEval();
    notifyListeners();
  }

  void clear() {
    input = '';
    output = '0';
    isFinal = false;
    notifyListeners();
  }

  void del() {
    if (input.isNotEmpty) {
      input = input.substring(0, input.length - 1);
    }
    isFinal = false;
    _tryEval();
    notifyListeners();
  }

  void percent() {
    input += '%';
    isFinal = false;
    _tryEval();
    notifyListeners();
  }

  void toggleSign() {
    if (input.isEmpty) return;
    input = '(-1)*($input)';
    isFinal = false;
    _tryEval();
    notifyListeners();
  }

  void _tryEval() {
    if (input.isEmpty) {
      output = '0';
      notifyListeners();
      return;
    }
    try {
      final n = _normalize(input);
      final exp = Parser().parse(n);
      final v = exp.evaluate(EvaluationType.REAL, ContextModel());
      output = _fmt(v);
      notifyListeners();
    } catch (_) {
      // ignore for live preview
    }
  }

  void evaluate() {
    try {
      final n = _normalize(input);
      final exp = Parser().parse(n);
      final v = exp.evaluate(EvaluationType.REAL, ContextModel());
      output = _fmt(v);
      isFinal = true;
      history.insert(0, '$input = $output');
      savePersist();
    } catch (_) {
      output = 'Error';
    }
    notifyListeners();
  }

  String _fmt(num v) {
    if (v.isNaN || v.isInfinite) return v.toString();
    if (v is double && v == v.roundToDouble()) return v.toInt().toString();
    return double.parse(v.toStringAsPrecision(12)).toString();
  }

  // memory ops
  void mAdd() {
    memory += double.tryParse(output) ?? 0.0;
    savePersist();
    notifyListeners();
  }

  void mSub() {
    memory -= double.tryParse(output) ?? 0.0;
    savePersist();
    notifyListeners();
  }

  void mRecall() {
    input += _fmt(memory);
    _tryEval();
    notifyListeners();
  }

  void mClear() {
    memory = 0;
    savePersist();
    notifyListeners();
  }
}

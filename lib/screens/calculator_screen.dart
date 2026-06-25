import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/calc_button.dart';
import '../utils/expression_utils.dart';

class CalculatorScreen extends StatefulWidget {
  final VoidCallback? leadingArrowToSimple;
  final VoidCallback? trailingArrowToScientific;
  const CalculatorScreen({super.key, this.leadingArrowToSimple, this.trailingArrowToScientific});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String input = '';
  String output = '0';
  final List<String> history = [];
  double memory = 0;

  @override
  void initState() {
    super.initState();
    _loadPersist();
  }

  Future<void> _loadPersist() async {
    final prefs = await SharedPreferences.getInstance();
    memory = prefs.getDouble('memory') ?? 0;
    history.addAll(prefs.getStringList('history_sci') ?? []);
    setState(() {});
  }

  Future<void> _savePersist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('memory', memory);
    await prefs.setStringList('history_sci', history.take(50).toList());
  }

  void _append(String t) {
    setState(() => input += t);
    _tryEvaluate();
  }

  void _clear() => setState(() {
        input = '';
        output = '0';
      });

  void _delete() {
    if (input.isNotEmpty) {
      setState(() => input = input.substring(0, input.length - 1));
      _tryEvaluate();
    }
  }

  void _toggleSign() {
    if (input.isNotEmpty) {
      setState(() => input = '(-1)*($input)');
      _tryEvaluate();
    }
  }

  void _percent() {
    setState(() => input += '%');
    _tryEvaluate();
  }

  void _tryEvaluate() {
    if (input.isEmpty) return;
    try {
      String expStr = normalizeExpression(input).replaceAll('%', '/100');
      final exp = Parser().parse(expStr);
      final val = exp.evaluate(EvaluationType.REAL, ContextModel());
      setState(() => output = _fmt(val));
    } catch (_) {}
  }

  void _evaluate() {
    try {
      String expStr = normalizeExpression(input).replaceAll('%', '/100');
      final exp = Parser().parse(expStr);
      final val = exp.evaluate(EvaluationType.REAL, ContextModel());
      setState(() {
        output = _fmt(val);
        history.insert(0, "$input = $output");
      });
      _savePersist();
    } catch (_) {
      setState(() => output = "Error");
    }
  }

  String _fmt(num v) {
    if (v.isNaN || v.isInfinite) return v.toString();
    if (v is double && v == v.roundToDouble()) return v.toInt().toString();
    return double.parse(v.toStringAsPrecision(12)).toString();
  }

  void _mAdd() {
    setState(() => memory += double.tryParse(output) ?? 0);
    _savePersist();
  }

  void _mSub() {
    setState(() => memory -= double.tryParse(output) ?? 0);
    _savePersist();
  }

  void _mRecall() => setState(() => input += _fmt(memory));

  void _mClear() {
    setState(() => memory = 0);
    _savePersist();
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {
                  setState(() => history.clear());
                  _savePersist();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.delete_forever, color: Colors.red),
                label: const Text("Clear History", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (_, i) => ListTile(
                title: Text(history[i], style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => input = history[i].split(' = ').first);
                  _tryEvaluate();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Scientific Calculator"),
        leading: IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {/* settings future */}),
        actions: [
          IconButton(icon: const Icon(Icons.history_rounded), onPressed: _showHistory),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerRight,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  child: Text(input, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(output,
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: scheme.primary)),
              ),
            ),
            Row(
              children: [
                IconButton(icon: const Icon(Icons.arrow_back_ios_new), onPressed: widget.leadingArrowToSimple),
                const Spacer(),
                IconButton(icon: const Icon(Icons.arrow_forward_ios), onPressed: widget.trailingArrowToScientific),
              ],
            ),
            Expanded(
              child: GridView.count(
                crossAxisCount: 7,
                padding: const EdgeInsets.all(6),
                childAspectRatio: 1,
                children: [
                  CalcButton(text: 'sin', onTap: () => _append('sin('), small: true),
                  CalcButton(text: 'cos', onTap: () => _append('cos('), small: true),
                  CalcButton(text: 'tan', onTap: () => _append('tan('), small: true),
                  CalcButton(text: 'ln', onTap: () => _append('ln('), small: true),
                  CalcButton(text: 'log', onTap: () => _append('log('), small: true),
                  CalcButton(text: '√', onTap: () => _append('sqrt('), small: true),
                  CalcButton(text: 'x²', onTap: () => _append('^2'), small: true),
                  CalcButton(text: 'xʸ', onTap: () => _append('^'), small: true),
                  CalcButton(text: '(', onTap: () => _append('('), small: true),
                  CalcButton(text: ')', onTap: () => _append(')'), small: true),
                  CalcButton(text: 'AC', bg: Colors.red.withOpacity(.15), fg: Colors.red, onTap: _clear, small: true),
                  CalcButton(text: 'DEL', onTap: _delete, small: true),
                  CalcButton(text: '±', onTap: _toggleSign, small: true),
                  CalcButton(text: '%', onTap: _percent, small: true),
                  CalcButton(text: '÷', bg: scheme.primaryContainer, onTap: () => _append('÷'), small: true),
                  CalcButton(text: '7', onTap: () => _append('7'), small: true),
                  CalcButton(text: '8', onTap: () => _append('8'), small: true),
                  CalcButton(text: '9', onTap: () => _append('9'), small: true),
                  CalcButton(text: '×', bg: scheme.primaryContainer, onTap: () => _append('×'), small: true),
                  CalcButton(text: 'M+', onTap: _mAdd, small: true),
                  CalcButton(text: '4', onTap: () => _append('4'), small: true),
                  CalcButton(text: '5', onTap: () => _append('5'), small: true),
                  CalcButton(text: '6', onTap: () => _append('6'), small: true),
                  CalcButton(text: '-', bg: scheme.primaryContainer, onTap: () => _append('-'), small: true),
                  CalcButton(text: 'M-', onTap: _mSub, small: true),
                  CalcButton(text: '1', onTap: () => _append('1'), small: true),
                  CalcButton(text: '2', onTap: () => _append('2'), small: true),
                  CalcButton(text: '3', onTap: () => _append('3'), small: true),
                  CalcButton(text: '+', bg: scheme.primaryContainer, onTap: () => _append('+'), small: true),
                  CalcButton(text: 'MR', onTap: _mRecall, small: true),
                  CalcButton(text: '0', onTap: () => _append('0'), small: true),
                  CalcButton(text: '.', onTap: () => _append('.'), small: true),
                  CalcButton(text: 'e', onTap: () => _append('${math.e}'), small: true),
                  CalcButton(text: 'π', onTap: () => _append('${math.pi}'), small: true),
                  CalcButton(text: 'MC', onTap: _mClear, small: true),
                  CalcButton(text: '=', bg: scheme.primary, fg: Colors.white, onTap: _evaluate, small: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

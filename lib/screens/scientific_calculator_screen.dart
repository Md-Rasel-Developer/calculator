import 'dart:ui';
import 'package:flutter/material.dart';
import '../utils/calculator_model.dart';
import '../widgets/calc_button.dart';

class ScientificCalculatorScreen extends StatefulWidget {
  final CalculatorModel model;
  final Color highlightColor;
  final Widget toggleButton;

  const ScientificCalculatorScreen({
    super.key,
    required this.model,
    required this.toggleButton,
    this.highlightColor = const Color(0xFF3DEDF3),
  });

  @override
  State<ScientificCalculatorScreen> createState() =>
      _ScientificCalculatorScreenState();
}

class _ScientificCalculatorScreenState
    extends State<ScientificCalculatorScreen> {
  bool _justEvaluated = false;

  @override
  void initState() {
    super.initState();
    widget.model.addListener(_onModel);
  }

  @override
  void dispose() {
    widget.model.removeListener(_onModel);
    super.dispose();
  }

  void _onModel() => setState(() {});

  void _onEqualPressed() {
    widget.model.evaluate();
    setState(() => _justEvaluated = true);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                  color: Colors.white.withOpacity(0.05),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (!_justEvaluated)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Text(
                          widget.model.input,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    if (!_justEvaluated) const SizedBox(height: 10),
                    Text(
                      widget.model.output,
                      style: TextStyle(
                        fontSize: _justEvaluated ? 42 : 34,
                        fontWeight: FontWeight.w900,
                        color: widget.highlightColor.withOpacity(
                          _justEvaluated ? 1.0 : 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        widget.toggleButton,
        const SizedBox(height: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: GridView.count(
              crossAxisCount: 6,
              mainAxisSpacing: 7,
              crossAxisSpacing: 7,
              childAspectRatio: 1.2,
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                _k('sin', () => _append('sin(')),
                _k('cos', () => _append('cos(')),
                _k('tan', () => _append('tan(')),
                _k('ln', () => _append('ln(')),
                _k('log', () => _append('log(')),
                _k('!', () => _append('!')),
                _k('√', () => _append('√(')),
                _k('x²', () => _append('^2')),
                _k('xʸ', () => widget.model.opAppend('^')),
                _k('(', () => _append('(')),
                _k(')', () => _append(')')),
                _k('sin⁻¹', () => _append('asin(')),
                _k('AC', () {
                  widget.model.clear();
                  _justEvaluated = false;
                  setState(() {});
                }, fg: widget.highlightColor, bg: widget.highlightColor.withOpacity(.12)),
                _k('%', () => widget.model.percent(), fg: widget.highlightColor),
                _k('⌫', () => widget.model.del(), fg: widget.highlightColor),
                _k('÷', () => widget.model.opAppend('÷'), fg: widget.highlightColor),
                _k('M+', () => _append('M+')),
                _k('cos⁻¹', () => _append('acos(')),
                _k('7', () => _append('7')),
                _k('8', () => _append('8')),
                _k('9', () => _append('9')),
                _k('×', () => widget.model.opAppend('×'), fg: widget.highlightColor),
                _k('M-', () => _append('M-')),
                _k('tan⁻¹', () => _append('atan(')),
                _k('4', () => _append('4')),
                _k('5', () => _append('5')),
                _k('6', () => _append('6')),
                _k('-', () => widget.model.opAppend('-'), fg: widget.highlightColor),
                _k('MR', () => _append('MR')),
                _k('10^', () => _append('10^')),
                _k('1', () => _append('1')),
                _k('2', () => _append('2')),
                _k('3', () => _append('3')),
                _k('+', () => widget.model.opAppend('+'), fg: widget.highlightColor),
                _k('e', () => _append('e')),
                _k('π', () => _append('π')),
                _k('0', () => _append('0')),
                _k('00', () => _append('00')),
                _k('.', () => _append('.')),
                _k('=', _onEqualPressed, fg: widget.highlightColor, filled: true),
                _k('Ans', () => _append('Ans')),
                _k('eˣ', () => _append('e^')),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _append(String value) {
    widget.model.append(value);
    setState(() => _justEvaluated = false);
  }

  Widget _k(String t, VoidCallback onTap,
      {Color? bg, Color? fg, bool filled = false}) {
    return CalcButton(
      text: t,
      onTap: onTap,
      bg: bg,
      fg: fg,
      small: true,
      filled: filled,
    );
  }
}

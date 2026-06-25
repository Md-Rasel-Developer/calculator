import 'dart:ui'; 
import 'package:flutter/material.dart';
import '../utils/calculator_model.dart';
import '../widgets/calc_button.dart';

class UltimateCalculatorScreen extends StatefulWidget {   // 🔥 ঠিক করা হলো
  final CalculatorModel model;
  final Color highlightColor;
  final Widget toggleButton;

  const UltimateCalculatorScreen({
    super.key,
    required this.model,
    required this.toggleButton,
    this.highlightColor = const Color(0xFF3DEDF3),
  });

  @override
  State<UltimateCalculatorScreen> createState() => _UltimateCalculatorScreenState();
}

class _UltimateCalculatorScreenState extends State<UltimateCalculatorScreen> {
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
        // ================= Display Area =================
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

        // ================= Keypad =================
        Expanded(
          child: GridView.count(
            crossAxisCount: 4,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 40),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 1.3,
            children: [
              CalcButton(
                text: 'AC',
                onTap: () {
                  widget.model.clear();
                  setState(() => _justEvaluated = false);
                },
                fg: widget.highlightColor,
              ),
              CalcButton(
                text: '%',
                onTap: () {
                  widget.model.percent();
                  setState(() => _justEvaluated = false);
                },
                fg: widget.highlightColor,
              ),
              CalcButton(
                text: 'DEL',
                onTap: () {
                  widget.model.del();
                  setState(() => _justEvaluated = false);
                },
                fg: widget.highlightColor,
              ),
              CalcButton(
                text: '÷',
                onTap: () {
                  widget.model.opAppend('÷');
                  setState(() => _justEvaluated = false);
                },
                fg: widget.highlightColor,
              ),
              CalcButton(text: '7', onTap: () {
                widget.model.append('7');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(text: '8', onTap: () {
                widget.model.append('8');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(text: '9', onTap: () {
                widget.model.append('9');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(
                text: '×',
                onTap: () {
                  widget.model.opAppend('×');
                  setState(() => _justEvaluated = false);
                },
                fg: widget.highlightColor,
              ),
              CalcButton(text: '4', onTap: () {
                widget.model.append('4');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(text: '5', onTap: () {
                widget.model.append('5');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(text: '6', onTap: () {
                widget.model.append('6');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(
                text: '-',
                onTap: () {
                  widget.model.opAppend('-');
                  setState(() => _justEvaluated = false);
                },
                fg: widget.highlightColor,
              ),
              CalcButton(text: '1', onTap: () {
                widget.model.append('1');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(text: '2', onTap: () {
                widget.model.append('2');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(text: '3', onTap: () {
                widget.model.append('3');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(
                text: '+',
                onTap: () {
                  widget.model.opAppend('+');
                  setState(() => _justEvaluated = false);
                },
                fg: widget.highlightColor,
              ),
              CalcButton(text: '0', onTap: () {
                widget.model.append('0');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(text: '00', onTap: () {
                widget.model.append('00');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(text: '.', onTap: () {
                widget.model.append('.');
                setState(() => _justEvaluated = false);
              }),
              CalcButton(
                text: '=',
                onTap: _onEqualPressed,
                fg: widget.highlightColor,
                filled: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

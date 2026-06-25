import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalcButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final Color? bg;
  final Color? fg;
  final bool small;
  final bool filled;

  const CalcButton({
    super.key,
    required this.text,
    required this.onTap,
    this.bg,
    this.fg,
    this.small = false,
    this.filled = false,
  });

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton> {
  bool _pressed = false;
  bool _vibrate = true;
  bool _haptic = true;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _vibrate = prefs.getBool('vibrate') ?? true;
      _haptic = prefs.getBool('haptic') ?? true;
    });
  }

  void _triggerFeedback() {
    if (_vibrate) {
      HapticFeedback.vibrate(); // পুরনো "long vibration"
    }
    if (_haptic) {
      HapticFeedback.lightImpact(); // ছোট হ্যাপ্টিক ইমপ্যাক্ট
    }
  }

  void _onTapDown(_) => setState(() => _pressed = true);

  void _onTapUp(_) {
    setState(() => _pressed = false);
    _triggerFeedback(); // প্রেস শেষ হলে feedback দিবে
    widget.onTap();
  }

  void _onTapCancel() => setState(() => _pressed = false);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = widget.bg ?? Colors.white.withOpacity(0.1);
    final fg = widget.fg ?? scheme.onSurface;
    final size = widget.small ? 56.0 : 74.0;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(widget.filled ? 0.25 : 0.15),
                    Colors.white.withOpacity(widget.filled ? 0.15 : 0.05),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    offset: Offset(3, _pressed ? 2 : 6),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  widget.text,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    fontSize: widget.small ? 14 : 20,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


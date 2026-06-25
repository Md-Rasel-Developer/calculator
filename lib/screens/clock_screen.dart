// lib/screens/clock_screen.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key});
  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen> {
  late Timer _tick;
  DateTime _now = DateTime.now();
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  Duration _timerLeft = const Duration(minutes: 1);

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _now = DateTime.now()));
  }

  @override
  void dispose() {
    _tick.cancel();
    _timer?.cancel();
    super.dispose();
  }

  void _startStopwatch() {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
    } else {
      _stopwatch.start();
    }
    setState(() {});
  }

  void _resetStopwatch() {
    _stopwatch.reset();
    setState(() {});
  }

  void _startTimer(Duration d) {
    _timer?.cancel();
    _timerLeft = d;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timerLeft.inSeconds <= 0) {
        t.cancel();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Timer finished')));
        setState(() {});
      } else {
        setState(() { _timerLeft -= const Duration(seconds: 1); });
      }
    });
    setState(() {});
  }

  String _two(int n) => n.toString().padLeft(2,'0');

  @override
  Widget build(BuildContext context) {
    final h = _two(_now.hour);
    final m = _two(_now.minute);
    final s = _two(_now.second);
    final sw = _stopwatch.elapsed;
    return Scaffold(
      appBar: AppBar(title: const Text('Clock')),
      body: DefaultTabController(
        length: 3,
        child: Column(children: [
          const TabBar(tabs: [Tab(text:'Clock'), Tab(text:'Stopwatch'), Tab(text:'Timer')]),
          Expanded(
            child: TabBarView(children: [
              Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('$h:$m:$s', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)), const SizedBox(height:12), SizedBox(width:260,height:260, child: CustomPaint(painter: _AnalogPainter(_now)))])),
              Padding(padding: const EdgeInsets.all(24), child: Column(children: [Text('${_two(sw.inHours)}:${_two(sw.inMinutes%60)}:${_two(sw.inSeconds%60)}', style: const TextStyle(fontSize:40)), const SizedBox(height:12), Wrap(spacing:12, children: [FilledButton(onPressed: _startStopwatch, child: Text(_stopwatch.isRunning?'Pause':'Start')), OutlinedButton(onPressed: _resetStopwatch, child: const Text('Reset'))]) ])),
              Padding(padding: const EdgeInsets.all(24), child: Column(children: [Text('${_two(_timerLeft.inHours)}:${_two(_timerLeft.inMinutes%60)}:${_two(_timerLeft.inSeconds%60)}', style: const TextStyle(fontSize:40)), const SizedBox(height:12), Wrap(spacing:12, children: [FilledButton(onPressed: () => _startTimer(const Duration(minutes:1)), child: const Text('1:00')), FilledButton(onPressed: () => _startTimer(const Duration(seconds:10)), child: const Text('0:10')), OutlinedButton(onPressed: () { _timer?.cancel(); setState(() {}); }, child: const Text('Stop'))]) ])),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _AnalogPainter extends CustomPainter {
  final DateTime now;
  _AnalogPainter(this.now);
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide/2 - 6;
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = Colors.white24;
    canvas.drawCircle(c, r, paint);
    for (int i=0;i<60;i++){
      final a = 2*pi * (i/60);
      final p1 = c + Offset(cos(a), sin(a)) * (r - (i%5==0?14:8));
      final p2 = c + Offset(cos(a), sin(a)) * r;
      canvas.drawLine(p1,p2, paint);
    }
    final sec = now.second + now.millisecond/1000.0;
    final min = now.minute + sec/60.0;
    final hour = (now.hour % 12) + min/60.0;

    _hand(canvas, c, r*0.6, hour/12*2*pi, 6);
    _hand(canvas, c, r*0.8, min/60*2*pi, 4);
    _hand(canvas, c, r*0.9, sec/60*2*pi, 2, color: Colors.redAccent);
  }

  void _hand(Canvas canvas, Offset c, double len, double angle, double width, {Color? color}) {
    final p = Paint()..strokeWidth = width..strokeCap = StrokeCap.round..color = color ?? Colors.white70;
    final end = c + Offset(cos(angle - pi/2), sin(angle - pi/2)) * len;
    canvas.drawLine(c, end, p);
  }

  @override
  bool shouldRepaint(covariant _AnalogPainter oldDelegate) => true;
}

// lib/screens/graph_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});
  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  final _ctrl = TextEditingController(text: 'sin(x)+x/5');
  final _from = TextEditingController(text: '-10');
  final _to   = TextEditingController(text: '10');
  List<Offset> pts = [];
  double minY = -10, maxY = 10;

  void _plot() {
    final expr = _ctrl.text.trim();
    final from = double.tryParse(_from.text) ?? -10;
    final to = double.tryParse(_to.text) ?? 10;
    if (to <= from) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('"To" must be > "From"')));
      return;
    }
    final step = ((to-from)/600).clamp(0.0001, 0.5);
    final p = Parser();
    Expression e;
    try {
      e = p.parse(expr.replaceAll('π','pi').replaceAll('×','*').replaceAll('÷','/'));
    } catch (err) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid expression')));
      return;
    }
    final cm = ContextModel();
    final tmp = <Offset>[];
    double localMin = double.infinity, localMax = double.negativeInfinity;
    for (double x = from; x <= to; x += step) {
      cm.bindVariableName('x', Number(x));
      try {
        final v = e.evaluate(EvaluationType.REAL, cm);
        if (v is num && v.isFinite) {
          final y = v.toDouble();
          tmp.add(Offset(x, y));
          if (y < localMin) localMin = y;
          if (y > localMax) localMax = y;
        }
      } catch (_) {}
    }
    if (tmp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No valid points')));
      return;
    }
    setState(() {
      pts = tmp;
      minY = localMin - (localMax-localMin)*0.12;
      maxY = localMax + (localMax-localMin)*0.12;
      if (minY==maxY) { minY -= 1; maxY += 1; }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _plot());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Graph Plotter')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          TextField(controller: _ctrl, decoration: const InputDecoration(labelText: 'f(x) =', hintText: 'e.g. sin(x) + x^2'), onChanged: (_) {}),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextField(controller: _from, decoration: const InputDecoration(labelText: 'From'), keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: _to, decoration: const InputDecoration(labelText: 'To'), keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true))),
            const SizedBox(width: 8),
            FilledButton(onPressed: _plot, child: const Icon(Icons.show_chart))
          ]),
          const SizedBox(height: 12),
          SizedBox(height: 360, child: CustomPaint(painter: _GraphPainter(points: pts, xmin: double.tryParse(_from.text) ?? -10, xmax: double.tryParse(_to.text) ?? 10, ymin: minY, ymax: maxY))),
        ],
      ),
    );
  }
}

class _GraphPainter extends CustomPainter {
  final List<Offset> points;
  final double xmin, xmax, ymin, ymax;
  _GraphPainter({required this.points, required this.xmin, required this.xmax, required this.ymin, required this.ymax});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.grey.withOpacity(.25)..style = PaintingStyle.stroke;
    final plotRect = Rect.fromLTWH(14, 12, size.width - 28, size.height - 24);
    // grid
    for (int i=0;i<=10;i++){
      final y = plotRect.top + i*plotRect.height/10;
      canvas.drawLine(Offset(plotRect.left,y), Offset(plotRect.right,y), paint);
    }
    for (int i=0;i<=10;i++){
      final x = plotRect.left + i*plotRect.width/10;
      canvas.drawLine(Offset(x,plotRect.top), Offset(x,plotRect.bottom), paint);
    }
    // axis
    final axis = Paint()..color = Colors.white.withOpacity(.85)..strokeWidth = 1.6;
    final xToPx = (double x) => plotRect.left + (x - xmin)/(xmax-xmin) * plotRect.width;
    final yToPx = (double y) => plotRect.bottom - (y - ymin)/(ymax-ymin) * plotRect.height;
    // draw curve
    if (points.isEmpty) return;
    final path = Path();
    bool started = false;
    for (final p in points) {
      final px = xToPx(p.dx);
      final py = yToPx(p.dy);
      if (!started) { path.moveTo(px,py); started=true; } else { path.lineTo(px,py); }
    }
    final curve = Paint()..color = Colors.tealAccent.shade200..style = PaintingStyle.stroke..strokeWidth = 2.4;
    canvas.drawPath(path, curve);
  }

  @override
  bool shouldRepaint(covariant _GraphPainter oldDelegate) => true;
}

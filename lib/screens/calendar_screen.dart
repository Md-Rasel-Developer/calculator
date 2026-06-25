// lib/screens/calendar_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime focus = DateTime(DateTime.now().year, DateTime.now().month);
  Map<String, List<String>> events = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('events') ?? '{}';
    final map = Map<String, dynamic>.from(json.decode(raw));
    events = map.map((k, v) => MapEntry(k, List<String>.from(v)));
    setState(() {});
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('events', json.encode(events));
  }

  String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _addEvent(DateTime day) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Event'),
        content: TextField(controller: ctrl),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () {
                final k = _key(day);
                events.putIfAbsent(k, () => []);
                events[k]!.add(ctrl.text.trim());
                _save();
                setState(() {});
                Navigator.pop(context);
              },
              child: const Text('Add'))
        ],
      ),
    );
  }

  void _editEvent(DateTime day, int idx) async {
    final k = _key(day);
    final ctrl = TextEditingController(text: events[k]![idx]);
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit'),
        content: TextField(controller: ctrl),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
          TextButton(
              onPressed: () {
                events[k]!.removeAt(idx);
                if (events[k]!.isEmpty) events.remove(k);
                _save();
                setState(() {});
                Navigator.pop(context);
              },
              child: const Text('Delete',
                  style: TextStyle(color: Colors.red))),
          FilledButton(
              onPressed: () {
                events[k]![idx] = ctrl.text.trim();
                _save();
                setState(() {});
                Navigator.pop(context);
              },
              child: const Text('Save'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final monthStart = DateTime(focus.year, focus.month, 1);
    final startWeek = monthStart.weekday % 7;
    final totalDays = DateTime(focus.year, focus.month + 1, 0).day;

    final days = <DateTime>[];
    for (int i = 0; i < startWeek; i++) {
      days.add(monthStart.subtract(Duration(days: startWeek - i)));
    }
    for (int d = 1; d <= totalDays; d++) {
      days.add(DateTime(focus.year, focus.month, d));
    }
    while (days.length % 7 != 0) {
      days.add(days.last.add(const Duration(days: 1)));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Row(children: [
            IconButton(
                onPressed: () =>
                    setState(() => focus = DateTime(focus.year, focus.month - 1)),
                icon: const Icon(Icons.chevron_left)),
            Expanded(
                child: Center(
                    child: Text(
                        '${_monthName(focus.month)} ${focus.year}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)))),
            IconButton(
                onPressed: () =>
                    setState(() => focus = DateTime(focus.year, focus.month + 1)),
                icon: const Icon(Icons.chevron_right))
          ]),
          const SizedBox(height: 8),
          Row(children: const [
            _Dow('Sun'),
            _Dow('Mon'),
            _Dow('Tue'),
            _Dow('Wed'),
            _Dow('Thu'),
            _Dow('Fri'),
            _Dow('Sat')
          ]),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              itemCount: days.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7, mainAxisSpacing: 6, crossAxisSpacing: 6),
              itemBuilder: (_, i) {
                final d = days[i];
                final inMonth = d.month == focus.month;
                final key = _key(d);
                final has = events.containsKey(key);
                final today = _isSame(d, DateTime.now());
                return GestureDetector(
                  onTap: () => _addEvent(d),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: inMonth
                          ? Theme.of(context).colorScheme.surface
                          : Theme.of(context).colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: today
                          ? Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 2)
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${d.day}',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: inMonth ? null : Colors.grey)),
                        const Spacer(),
                        if (has)
                          ...List.generate(
                            events[key]!.take(3).length,
                            (index) => InkWell(
                              onTap: () => _editEvent(d, index),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 4),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withOpacity(.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  events[key]![index],
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary),
                                ),
                              ),
                            ),
                          )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }

  String _monthName(int m) {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return names[m - 1];
  }

  bool _isSame(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _Dow extends StatelessWidget {
  final String t;
  const _Dow(this.t);
  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: Center(
            child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700))));
  }
}

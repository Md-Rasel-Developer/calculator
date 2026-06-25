import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ultimate_calculator_screen.dart';
import 'calculator_screen.dart' as scientific;
import 'unit_converter_screen.dart';
import 'currency_converter_screen.dart';
import 'graph_screen.dart';

class CalculatorHub extends StatefulWidget {
  const CalculatorHub({super.key});

  @override
  State<CalculatorHub> createState() => _CalculatorHubState();
}

class _CalculatorHubState extends State<CalculatorHub> {
  bool _isScientific = false;

  Future<void> _loadMode() async {
    final p = await SharedPreferences.getInstance();
    setState(() => _isScientific = p.getBool('isScientific') ?? false);
  }

  Future<void> _persistMode() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('isScientific', _isScientific);
  }

  @override
  void initState() {
    super.initState();
    _loadMode();
  }

  void _toggleToScientific() {
    setState(() { _isScientific = true; });
    _persistMode();
  }

  void _toggleToUltimate() {
    setState(() { _isScientific = false; });
    _persistMode();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              // Simple settings sheet (theme etc.)
              showModalBottomSheet(
                context: context,
                builder: (_) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.settings, size: 28),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Settings coming soon', style: TextStyle(fontSize: 16))),
                    ],
                  ),
                ),
              );
            },
          ),
          title: const Text('Ultimate Calculator'),
          centerTitle: false,
          bottom: const TabBar(
            isScrollable: false,
            tabs: [
              Tab(text: 'Calculator'),
              Tab(text: 'Unit Converter'),
              Tab(text: 'Currency'),
              Tab(text: 'Graph'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.history_rounded),
              onPressed: () {
                // history global could be implemented; for now per-screen histories exist
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Open history within calculators')));
              },
            ),
          ],
        ),
        body: TabBarView(
          children: [
            // Calculator tab -> either ultimate or scientific
            _isScientific
                ? scientific.CalculatorScreen(
                    leadingArrowToSimple: _toggleToUltimate,
                  )
                : UltimateCalculatorScreen(
                    trailingArrowToScientific: _toggleToScientific,
                  ),
            const UnitConverterScreen(),
            const CurrencyConverterScreen(),
            const GraphScreen(),
          ],
        ),
      ),
    );
  }
}

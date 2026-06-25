import 'package:flutter/material.dart';
import 'ultimate_calculator_screen.dart';
import 'calculator_screen.dart'; // Scientific (updated below)
import 'unit_converter_screen.dart';
import 'currency_converter_screen.dart';
import 'graph_screen.dart';

class CalculatorRoot extends StatefulWidget {
  final ValueChanged<bool> onToggleTheme;
  final bool isDark;
  const CalculatorRoot({super.key, required this.onToggleTheme, required this.isDark});

  @override
  State<CalculatorRoot> createState() => _CalculatorRootState();
}

class _CalculatorRootState extends State<CalculatorRoot> with TickerProviderStateMixin {
  bool isScientific = false;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // Top row: Settings (left) + Title + (History button will be inside the calculator views)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Settings / Theme',
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          showDragHandle: true,
                          builder: (_) => _SettingsSheet(
                            initialDark: widget.isDark,
                            onToggleTheme: widget.onToggleTheme,
                          ),
                        );
                      },
                      icon: const Icon(Icons.settings_rounded),
                    ),
                    const Spacer(),
                    const Text('Ultimate Calculator', style: TextStyle(fontWeight: FontWeight.w700)),
                    const Spacer(),
                  ],
                ),
              ),

              // Tab bar
              const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Calculator'),
                  Tab(text: 'Unit Converter'),
                  Tab(text: 'Currency'),
                  Tab(text: 'Graph'),
                ],
              ),

              // Tab pages
              Expanded(
                child: TabBarView(
                  children: [
                    // Calculator tab: Ultimate <-> Scientific switch
                    Column(
                      children: [
                        // Header with left/right arrows to switch view
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          child: Row(
                            children: [
                              if (isScientific)
                                IconButton(
                                  tooltip: 'Back to Ultimate',
                                  onPressed: () => setState(() => isScientific = false),
                                  icon: const Icon(Icons.chevron_right_rounded),
                                )
                              else
                                const SizedBox(width: 48),
                              Expanded(
                                child: Center(
                                  child: Text(
                                    isScientific ? 'Scientific Calculator' : 'Ultimate Calculator',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ),
                              if (!isScientific)
                                IconButton(
                                  tooltip: 'Go to Scientific',
                                  onPressed: () => setState(() => isScientific = true),
                                  icon: const Icon(Icons.chevron_left_rounded),
                                )
                              else
                                const SizedBox(width: 48),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: isScientific
                              ? const ScientificCalculator(embedded: true)
                              : const UltimateCalculator(embedded: true),
                        ),
                      ],
                    ),

                    // Unit Converter (body-only)
                    const UnitConverterBody(),

                    // Currency (body-only)
                    const CurrencyConverterBody(),

                    // Graph (body-only)
                    const GraphBody(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSheet extends StatefulWidget {
  final bool initialDark;
  final ValueChanged<bool> onToggleTheme;
  const _SettingsSheet({required this.initialDark, required this.onToggleTheme});

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  late bool isDark = widget.initialDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            title: const Text('Dark theme'),
            value: isDark,
            onChanged: (v) {
              setState(() => isDark = v);
              widget.onToggleTheme(v);
            },
          ),
          const SizedBox(height: 8),
          const ListTile(
            leading: Icon(Icons.info_outline_rounded),
            title: Text('Ultimate Calculator'),
            subtitle: Text('Simple mode + Scientific mode, unit & currency converter, graph plotter'),
          ),
        ],
      ),
    );
  }
}

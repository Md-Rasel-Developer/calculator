import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Screens
import 'screens/ultimate_calculator_screen.dart';
import 'screens/scientific_calculator_screen.dart';
import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/unit_converter_screen.dart';
import 'screens/currency_converter_screen.dart';
import 'screens/graph_screen.dart';
import 'screens/clock_screen.dart';
import 'screens/calendar_screen.dart';

// Utils
import 'utils/calculator_model.dart';
import 'utils/translation_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDark') ?? true;
  runApp(UltimateCalcProApp(initialDark: isDark));
}

class UltimateCalcProApp extends StatefulWidget {
  final bool initialDark;
  const UltimateCalcProApp({super.key, required this.initialDark});

  @override
  State<UltimateCalcProApp> createState() => _UltimateCalcProAppState();
}

class _UltimateCalcProAppState extends State<UltimateCalcProApp> {
  late ThemeMode _mode;
  String _accent = 'Teal';
  String _language = 'en';

  @override
  void initState() {
    super.initState();
    _mode = widget.initialDark ? ThemeMode.dark : ThemeMode.light;
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _accent = prefs.getString('accent') ?? 'Teal';
      _language = prefs.getString('langCode') ?? 'en';
    });
    TranslationHelper().setLanguage(_language);
  }

  void _toggleTheme([bool? toDark]) async {
    setState(() {
      if (toDark != null) {
        _mode = toDark ? ThemeMode.dark : ThemeMode.light;
      } else {
        _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', _mode == ThemeMode.dark);
  }

  Color _getAccent() {
    switch (_accent) {
      case 'Indigo':
        return Colors.indigo;
      case 'Amber':
        return Colors.amber;
      case 'Pink':
        return Colors.pink;
      default:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _getAccent();
    return MaterialApp(
      title: 'Ultimate Calculator Pro',
      themeMode: _mode,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.light),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color.fromARGB(113, 0, 0, 0),
      ),
      home: Shell(
        onToggleTheme: _toggleTheme,
        onSettingsChanged: _loadPrefs,
      ),
    );
  }
}

class Shell extends StatefulWidget {
  final void Function([bool? forceDark]) onToggleTheme;
  final void Function() onSettingsChanged;

  const Shell({
    super.key,
    required this.onToggleTheme,
    required this.onSettingsChanged,
  });

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with TickerProviderStateMixin {
  int _bottomIndex = 0;
  int _tabIndex = 0;
  bool _showScientific = false;

  final CalculatorModel _calcModel = CalculatorModel();
  late PageController _pageController;
  late TabController _tabBarController;

  @override
  void initState() {
    super.initState();
    _calcModel.loadPersist();
    _pageController = PageController(initialPage: _tabIndex);
    _tabBarController = TabController(length: 4, vsync: this, initialIndex: _tabIndex);

    // Page ↔ Tab sync
    _tabBarController.addListener(() {
      if (_tabBarController.indexIsChanging) {
        _pageController.animateToPage(
          _tabBarController.index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _calcModel.dispose();
    _pageController.dispose();
    _tabBarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = TranslationHelper.of(context);
    final isCalc = _bottomIndex == 0;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              floating: true,
              snap: true,
              pinned: true,
              title: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  isCalc
                      ? (_showScientific
                          ? t.text("scientific")
                          : t.text("calculator"))
                      : _bottomIndex == 1
                          ? t.text("clock")
                          : t.text("calendar"),
                  key: ValueKey("$_bottomIndex-$_tabIndex-$_showScientific"),
                ),
              ),
              centerTitle: true,
              leading: IconButton(
                tooltip: t.text("settings"),
                icon: const Icon(Icons.settings_outlined),
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SettingsScreen(
                        onToggleTheme: widget.onToggleTheme,
                        onChanged: widget.onSettingsChanged,
                      ),
                    ),
                  );
                  setState(() {});
                },
              ),
              actions: [
                if (isCalc)
                  IconButton(
                    tooltip: t.text("history"),
                    icon: const Icon(Icons.history_rounded),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        showDragHandle: true,
                        builder: (_) => HistoryScreen(model: _calcModel),
                      );
                    },
                  ),
              ],
              bottom: isCalc
                  ? TabBar(
                      controller: _tabBarController,
                      isScrollable: false,
                      indicatorColor: const Color.fromARGB(255, 90, 228, 233),
                      labelColor: const Color.fromARGB(255, 90, 228, 233),
                      unselectedLabelColor: Colors.grey,
                      indicatorWeight: 3,
                      tabs: [
                        Tab(text: t.text("Calculator")),
                        Tab(text: t.text("Unit Converter")),
                        Tab(text: t.text("Currency")),
                        Tab(text: t.text("Graph")),
                      ],
                    )
                  : null,
            ),
          ];
        },
        body: IndexedStack(
          index: _bottomIndex,
          children: [
            PageView(
              controller: _pageController,
              onPageChanged: (i) {
                setState(() => _tabIndex = i);
                _tabBarController.animateTo(i);
              },
              children: [
                _showScientific
                    ? ScientificCalculatorScreen(
                        model: _calcModel,
                        toggleButton: IconButton(
                          icon: const Icon(Icons.compare_arrows),
                          tooltip: t.text("calculator"),
                          onPressed: () {
                            setState(() {
                              _showScientific = false;
                            });
                          },
                        ),
                      )
                    : UltimateCalculatorScreen(
                        model: _calcModel,
                        toggleButton: IconButton(
                          icon: const Icon(Icons.science),
                          tooltip: t.text("scientific"),
                          onPressed: () {
                            setState(() {
                              _showScientific = true;
                            });
                          },
                        ),
                      ),
                // ✅ এখানে আর const বা parameter নেই
                UnitConverterScreen(),
                CurrencyConverterScreen(),
                GraphScreen(),
              ],
            ),
            ClockScreen(),
            CalendarScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _bottomIndex,
        onDestinationSelected: (i) => setState(() => _bottomIndex = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.calculate_outlined), label: t.text("calculator")),
          NavigationDestination(icon: const Icon(Icons.access_time), label: t.text("clock")),
          NavigationDestination(icon: const Icon(Icons.calendar_month), label: t.text("calendar")),
        ],
      ),
    );
  }
}

// lib/screens/unit_converter_screen.dart
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

const Color kAccentColor = Color(0xFF3DEDF3);

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final List<Map<String, dynamic>> categories = [
    {"name": "Length", "icon": Icons.straighten},
    {"name": "Area", "icon": Icons.crop_square},
    {"name": "Volume", "icon": Icons.local_drink},
    {"name": "Speed", "icon": Icons.speed},
    {"name": "Weight", "icon": Icons.monitor_weight},
    {"name": "Temperature", "icon": Icons.thermostat},
    {"name": "Power", "icon": Icons.bolt},
    {"name": "Pressure", "icon": Icons.compress},
    {"name": "BMI", "icon": Icons.fitness_center},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Unit Converter"),
        centerTitle: true,
        backgroundColor: Colors.blue,
        actions: const [
          Icon(Icons.settings),
          SizedBox(width: 10),
          Icon(Icons.history),
          SizedBox(width: 10),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          children: categories.map((cat) {
            return GestureDetector(
              onTap: () {
                if (cat['name'] == 'BMI') {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const BmiPage()),
                  );
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ConversionPage(title: cat['name'] as String),
                    ),
                  );
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.orange, Colors.pinkAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: Icon(
                        cat['icon'] as IconData,
                        key: ValueKey(cat['name']),
                        size: 46,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      cat['name'] as String,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// -------------------------
/// BMI Calculator Page
/// -------------------------
class BmiPage extends StatefulWidget {
  const BmiPage({super.key});

  @override
  State<BmiPage> createState() => _BmiPageState();
}

class _BmiPageState extends State<BmiPage> {
  final _age = TextEditingController(text: "22");
  final _heightPrimary = TextEditingController(text: "170");
  final _heightInch = TextEditingController(text: "0");
  final _weight = TextEditingController(text: "55");

  String gender = "Male";
  String heightUnit = "cm";
  String weightUnit = "kg";

  double _bmi = 0.0;

  void _calculateBMI() {
    double weight = double.tryParse(_weight.text) ?? 0;
    double heightCm;

    if (heightUnit == 'ft') {
      final feet = double.tryParse(_heightPrimary.text) ?? 0;
      final inch = double.tryParse(_heightInch.text) ?? 0;
      heightCm = feet * 30.48 + inch * 2.54;
    } else {
      heightCm = double.tryParse(_heightPrimary.text) ?? 0;
    }

    if (weightUnit == 'lb') weight *= 0.45359237;
    if (weightUnit == 'st') weight *= 6.35029318;

    if (weight > 0 && heightCm > 0) {
      final h = heightCm / 100.0;
      setState(() => _bmi = weight / (h * h));
    }
  }

  String _getBmiCategory() {
    if (_bmi <= 18.4) return "Underweight";
    if (_bmi <= 24.9) return "Normal";
    if (_bmi <= 29.9) return "Overweight";
    return "Obese";
  }

  Color _getBmiColor() {
    if (_bmi <= 18.4) return Colors.blue;
    if (_bmi <= 24.9) return Colors.green;
    if (_bmi <= 29.9) return Colors.orange;
    return Colors.red;
  }

  @override
  void initState() {
    super.initState();
    _calculateBMI();
    _age.addListener(_calculateBMI);
    _heightPrimary.addListener(_calculateBMI);
    _heightInch.addListener(_calculateBMI);
    _weight.addListener(_calculateBMI);
  }

  @override
  Widget build(BuildContext context) {
    const inputTextStyle = TextStyle(color: Colors.black, fontSize: 16);

    return Scaffold(
      appBar: AppBar(
        title: const Text("BMI Calculator"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Age + Gender
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _age,
                    style: inputTextStyle,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Age",
                      labelStyle: TextStyle(color: Colors.black),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ToggleButtons(
                  isSelected: [gender == "Male", gender == "Female"],
                  borderRadius: BorderRadius.circular(8),
                  fillColor: kAccentColor,
                  onPressed: (i) {
                    setState(() => gender = i == 0 ? "Male" : "Female");
                    _calculateBMI();
                  },
                  children: const [
                    Icon(Icons.male, size: 30),
                    Icon(Icons.female, size: 30),
                  ],
                )
              ],
            ),
            const SizedBox(height: 16),

            // Height
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _heightPrimary,
                    style: inputTextStyle,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: heightUnit == 'ft' ? 'Feet' : 'Height (cm)',
                      labelStyle: const TextStyle(color: Colors.black),
                      border: const OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                if (heightUnit == 'ft') ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _heightInch,
                      style: inputTextStyle,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Inch',
                        labelStyle: TextStyle(color: Colors.black),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: heightUnit,
                  dropdownColor: Colors.white,
                  style: const TextStyle(color: Colors.black),
                  items: const [
                    DropdownMenuItem(value: 'cm', child: Text('cm', style: TextStyle(color: Colors.black))),
                    DropdownMenuItem(value: 'ft', child: Text('ft', style: TextStyle(color: Colors.black))),
                  ],
                  onChanged: (v) => setState(() => heightUnit = v!),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Weight
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weight,
                    style: inputTextStyle,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Weight',
                      labelStyle: const TextStyle(color: Colors.black),
                      suffixText: weightUnit,
                      suffixStyle: const TextStyle(color: Colors.black),
                      border: const OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: weightUnit,
                  dropdownColor: Colors.white,
                  style: const TextStyle(color: Colors.black),
                  items: const [
                    DropdownMenuItem(value: 'kg', child: Text('kg', style: TextStyle(color: Colors.black))),
                    DropdownMenuItem(value: 'lb', child: Text('lb', style: TextStyle(color: Colors.black))),
                    DropdownMenuItem(value: 'st', child: Text('st', style: TextStyle(color: Colors.black))),
                  ],
                  onChanged: (v) => setState(() => weightUnit = v!),
                ),
              ],
            ),
            const SizedBox(height: 16),

            ElevatedButton.icon(
              icon: const Icon(Icons.calculate),
              label: const Text("Calculate"),
              style: ElevatedButton.styleFrom(
                backgroundColor: kAccentColor,
                foregroundColor: Colors.black,
              ),
              onPressed: _calculateBMI,
            ),
            const SizedBox(height: 20),

            // BMI Gauge
            Expanded(
              child: SfRadialGauge(
                axes: [
                  RadialAxis(
                    minimum: 10,
                    maximum: 40,
                    ranges: [
                      GaugeRange(startValue: 10, endValue: 18.4, color: Colors.blue),
                      GaugeRange(startValue: 18.5, endValue: 24.9, color: Colors.green),
                      GaugeRange(startValue: 25, endValue: 29.9, color: Colors.orange),
                      GaugeRange(startValue: 30, endValue: 40, color: Colors.red),
                    ],
                    pointers: [NeedlePointer(value: _bmi, enableAnimation: true)],
                    annotations: [
                      GaugeAnnotation(
                        widget: Text(
                          "${_bmi.toStringAsFixed(1)}\n${_getBmiCategory()}",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: _getBmiColor(),
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                        angle: 90,
                        positionFactor: 0.6,
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

/// -------------------------
/// Conversion Page
/// -------------------------
class ConversionPage extends StatefulWidget {
  final String title;
  const ConversionPage({super.key, required this.title});

  @override
  State<ConversionPage> createState() => _ConversionPageState();
}

class _ConversionPageState extends State<ConversionPage> {
  final _input = TextEditingController(text: "1");
  String from = "";
  String to = "";
  double result = 0;

  final Map<String, Map<String, double>> conversions = {
    "Length": {"m": 1, "cm": 0.01, "km": 1000, "ft": 0.3048},
    "Area": {"m²": 1, "cm²": 0.0001, "km²": 1000000, "ft²": 0.092903},
    "Volume": {"L": 1, "mL": 0.001, "m³": 1000, "ft³": 28.3168},
    "Speed": {"m/s": 1, "km/h": 0.277778, "mph": 0.44704},
    "Weight": {"kg": 1, "g": 0.001, "lb": 0.453592},
    "Temperature": {"°C": 1, "°F": 1, "K": 1},
    "Power": {"W": 1, "kW": 1000, "HP": 745.7},
    "Pressure": {"Pa": 1, "kPa": 1000, "bar": 100000, "psi": 6894.76},
  };

  List<String> get units => conversions[widget.title]!.keys.toList();

  @override
  void initState() {
    super.initState();
    from = units.first;
    to = units.last;
    _doConvert();
    _input.addListener(_doConvert);
  }

  void _doConvert() {
    final val = double.tryParse(_input.text) ?? 0;
    if (widget.title == "Temperature") {
      double c;
      if (from == "°C") c = val;
      else if (from == "°F") c = (val - 32) * 5 / 9;
      else c = val - 273.15;

      if (to == "°C") result = c;
      else if (to == "°F") result = c * 9 / 5 + 32;
      else result = c + 273.15;
    } else {
      final base = conversions[widget.title]!;
      result = val * base[from]! / base[to]!;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    const inputTextStyle = TextStyle(color: Colors.black, fontSize: 16);

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.title} Converter"),
        backgroundColor: const Color.fromARGB(255, 2, 107, 42),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _input,
              style: inputTextStyle,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Enter value",
                labelStyle: TextStyle(color: Colors.black),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: from,
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: Colors.black),
                    items: units
                        .map((u) => DropdownMenuItem(
                            value: u,
                            child: Text(u, style: TextStyle(color: Colors.black))))
                        .toList(),
                    onChanged: (v) => setState(() => {from = v!, _doConvert()}),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.swap_horiz, color: Colors.black),
                  onPressed: () => setState(() {
                    final t = from;
                    from = to;
                    to = t;
                    _doConvert();
                  }),
                ),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: to,
                    dropdownColor: Colors.white,
                    style: const TextStyle(color: Colors.black),
                    items: units
                        .map((u) => DropdownMenuItem(
                            value: u,
                            child: Text(u, style: TextStyle(color: Colors.black))))
                        .toList(),
                    onChanged: (v) => setState(() => {to = v!, _doConvert()}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              color: Colors.white,
              elevation: 4,
              child: ListTile(
                title: Text('$from → $to',
                    style: const TextStyle(color: Colors.black)),
                subtitle: const Text('Result',
                    style: TextStyle(color: Colors.black87)),
                trailing: Text(
                  result.toStringAsFixed(4),
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

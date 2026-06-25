import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dropdown_search/dropdown_search.dart';

class CurrencyConverterScreen extends StatefulWidget {
  const CurrencyConverterScreen({super.key});
  @override
  State<CurrencyConverterScreen> createState() =>
      _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen> {
  final _amt = TextEditingController(text: '100');
  Map<String, double> rates = {'USD': 1.0, 'BDT': 110.0, 'EUR': 0.92};
  String from = 'USD', to = 'BDT';
  String updated = '-';

  /// currency info (code → country name + flag emoji)
  final Map<String, String> currencyInfo = {
    'USD': '🇺🇸 United States Dollar',
    'EUR': '🇪🇺 Euro',
    'GBP': '🇬🇧 British Pound',
    'BDT': '🇧🇩 Bangladeshi Taka',
    'INR': '🇮🇳 Indian Rupee',
    'JPY': '🇯🇵 Japanese Yen',
    'AUD': '🇦🇺 Australian Dollar',
    'CAD': '🇨🇦 Canadian Dollar',
    'CNY': '🇨🇳 Chinese Yuan',
    'SAR': '🇸🇦 Saudi Riyal',
    'PKR': '🇵🇰 Pakistani Rupee',
    'NPR': '🇳🇵 Nepalese Rupee',
    'CHF': '🇨🇭 Swiss Franc',
    'AED': '🇦🇪 UAE Dirham',
    'ZAR': '🇿🇦 South African Rand',
    'TRY': '🇹🇷 Turkish Lira',
    'RUB': '🇷🇺 Russian Ruble',
    'SGD': '🇸🇬 Singapore Dollar',
    'HKD': '🇭🇰 Hong Kong Dollar',
  };

  @override
  void initState() {
    super.initState();
    _fetchRates();
  }

  Future<void> _fetchRates() async {
    try {
      final resp = await http.get(
        Uri.parse('https://api.exchangerate.host/latest?base=USD'),
      );
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        final map = Map<String, dynamic>.from(data['rates']);
        setState(() {
          rates = map.map((k, v) => MapEntry(k, (v as num).toDouble()));
          updated = DateTime.now().toString();
          if (!rates.containsKey(from)) from = 'USD';
          if (!rates.containsKey(to)) to = 'BDT';
        });
      }
    } catch (_) {
      // fallback থাকুক
    }
  }

  double _convert() {
    final a = double.tryParse(_amt.text) ?? 0;
    if (!rates.containsKey(from) || !rates.containsKey(to)) return 0;
    final usd = a / (rates[from] ?? 1.0);
    return usd * (rates[to] ?? 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final currencies = rates.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('Currency Converter')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            /// Amount Input
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _amt,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Enter Amount'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => setState(() => _amt.text = '100'),
                child: const Text('Reset'),
              ),
            ]),
            const SizedBox(height: 16),

            /// From Currency
            DropdownSearch<String>(
              items: currencies, // ✅ asyncItems বাদ
              itemAsString: (code) => "${currencyInfo[code] ?? code} ($code)",
              selectedItem: from,
              onChanged: (v) => setState(() => from = v!),
              popupProps: const PopupProps.menu(showSearchBox: true),
            ),
            const SizedBox(height: 8),

            /// To Currency
            DropdownSearch<String>(
              items: currencies, // ✅ asyncItems বাদ
              itemAsString: (code) => "${currencyInfo[code] ?? code} ($code)",
              selectedItem: to,
              onChanged: (v) => setState(() => to = v!),
              popupProps: const PopupProps.menu(showSearchBox: true),
            ),

            const SizedBox(height: 20),

            /// Result Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text('$from → $to'),
                subtitle: Text(
                  '1 $from = ${(rates[to] ?? 0) / (rates[from] ?? 1)} $to',
                ),
                trailing: Text(
                  _convert().toStringAsFixed(4),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 8),
            Row(children: [
              Text('Updated: $updated'),
              const Spacer(),
              IconButton(
                onPressed: _fetchRates,
                icon: const Icon(Icons.refresh),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

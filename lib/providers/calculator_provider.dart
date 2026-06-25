import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CalculatorProvider extends ChangeNotifier {
  String _expression = '';
  String _result = '0';
  bool _isDarkMode = false;
  List<String> history = [];
  double memory = 0;

  // Currency Converter
  Map<String, double> currencyRates = {};

  String get expression => _expression;
  String get result => _result;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void append(String value) {
    _expression += value;
    notifyListeners();
  }

  void clear() {
    _expression = '';
    _result = '0';
    notifyListeners();
  }

  void delete() {
    if (_expression.isNotEmpty) _expression = _expression.substring(0, _expression.length - 1);
    notifyListeners();
  }

  void calculate() {
    try {
      Parser p = Parser();
      Expression exp = p.parse(_expression.replaceAll('×', '*').replaceAll('÷', '/'));
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      _result = eval.toString();
      history.add('$_expression = $_result');
    } catch (e) {
      _result = 'Error';
    }
    notifyListeners();
  }

  void memoryAdd() {
    memory += double.tryParse(_result) ?? 0;
    notifyListeners();
  }

  void memorySubtract() {
    memory -= double.tryParse(_result) ?? 0;
    notifyListeners();
  }

  void memoryRecall() {
    _expression += memory.toString();
    notifyListeners();
  }

  void memoryClear() {
    memory = 0;
    notifyListeners();
  }

  // Currency API
  Future<void> fetchCurrencyRates() async {
    try {
      final response = await http.get(Uri.parse('https://api.exchangerate.host/latest'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        currencyRates = Map<String, double>.from(data['rates']);
      }
    } catch (e) {
      print('Currency fetch error: $e');
    }
    notifyListeners();
  }

  double convertCurrency(double amount, String from, String to) {
    if (currencyRates.isEmpty) return 0;
    double fromRate = currencyRates[from] ?? 1;
    double toRate = currencyRates[to] ?? 1;
    return amount / fromRate * toRate;
  }
}

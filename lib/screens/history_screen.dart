import 'package:flutter/material.dart';
import '../utils/calculator_model.dart';

class HistoryScreen extends StatefulWidget {
  final CalculatorModel model;
  const HistoryScreen({super.key, required this.model});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("History"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: "Clear All",
            onPressed: () {
              setState(() {
                widget.model.history.clear();
              });
            },
          ),
        ],
      ),
      body: widget.model.history.isEmpty
          ? const Center(child: Text("No history yet"))
          : ListView.builder(
              itemCount: widget.model.history.length,
              itemBuilder: (context, index) {
                final item = widget.model.history[index];
                return ListTile(
                  title: Text(item),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, color: Colors.redAccent),
                    onPressed: () {
                      setState(() {
                        widget.model.history.removeAt(index);
                      });
                    },
                  ),
                  onTap: () {
                    widget.model.evaluate();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Re-evaluated expression")),
                    );
                  },
                );
              },
            ),
    );
  }
}

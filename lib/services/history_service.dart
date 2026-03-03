import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryItem {
  final double bill;
  final double tipPerc;
  final double total;
  final DateTime date;

  HistoryItem({
    required this.bill,
    required this.tipPerc,
    required this.total,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'bill': bill,
        'tipPerc': tipPerc,
        'total': total,
        'date': date.toIso8601String(),
      };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        bill: json['bill'],
        tipPerc: json['tipPerc'],
        total: json['total'],
        date: DateTime.parse(json['date']),
      );
}

class HistoryService {
  static const String _historyKey = 'calculation_history';
  static const int _maxHistoryItems = 15;

  Future<void> saveCalculation(double bill, double tipPerc, double total) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> historyStrings = prefs.getStringList(_historyKey) ?? [];

    final newItem = HistoryItem(
      bill: bill,
      tipPerc: tipPerc,
      total: total,
      date: DateTime.now(),
    );

    // Add new item to start of list
    historyStrings.insert(0, jsonEncode(newItem.toJson()));

    // Keep only the latest elements
    if (historyStrings.length > _maxHistoryItems) {
      historyStrings = historyStrings.take(_maxHistoryItems).toList();
    }

    await prefs.setStringList(_historyKey, historyStrings);
  }

  Future<List<HistoryItem>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> historyStrings = prefs.getStringList(_historyKey) ?? [];

    return historyStrings
        .map((str) => HistoryItem.fromJson(jsonDecode(str)))
        .toList();
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}

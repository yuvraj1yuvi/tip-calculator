import 'package:flutter/material.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final Function(String) onCurrencyChanged;
  
  const SettingsScreen({super.key, required this.onCurrencyChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _settingsService = SettingsService();
  String _currentCurrency = SettingsService.defaultCurrency;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final currency = await _settingsService.getCurrency();
    setState(() {
      _currentCurrency = currency;
      _isLoading = false;
    });
  }

  Future<void> _updateCurrency(String symbol) async {
    await _settingsService.saveCurrency(symbol);
    setState(() {
      _currentCurrency = symbol;
    });
    widget.onCurrencyChanged(symbol);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Preferences',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text('Currency Symbol'),
              trailing: DropdownButton<String>(
                value: _currentCurrency,
                underline: const SizedBox(),
                items: SettingsService.availableCurrencies.map((String symbol) {
                  return DropdownMenuItem<String>(
                    value: symbol,
                    child: Text(symbol, style: const TextStyle(fontSize: 20)),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    _updateCurrency(newValue);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'About',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Version'),
              trailing: Text('2.0.0'),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _currencyKey = 'selected_currency';
  
  // Default currency symbol
  static const String defaultCurrency = '₹';
  
  // Available currencies
  static const List<String> availableCurrencies = ['₹', '\$', '€', '£', '¥'];

  /// Save selected currency
  Future<void> saveCurrency(String symbol) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, symbol);
  }

  /// Get selected currency
  Future<String> getCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currencyKey) ?? defaultCurrency;
  }
}

import 'package:flutter/material.dart';
import '../models/tip_calculation.dart';
import '../theme/app_theme.dart';
import '../widgets/bill_input_card.dart';
import '../widgets/tip_selector.dart';
import '../widgets/split_selector.dart';
import '../widgets/result_card.dart';
import '../services/settings_service.dart';
import '../services/history_service.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class CalculatorScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;

  const CalculatorScreen({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> 
    with SingleTickerProviderStateMixin {
  final TextEditingController _billController = TextEditingController();
  final TextEditingController _taxController = TextEditingController();
  final TextEditingController _customTipController = TextEditingController();
  final HistoryService _historyService = HistoryService();
  final SettingsService _settingsService = SettingsService();
  
  String _currency = '₹';
  double _billAmount = 0;
  double _taxAmount = 0;
  double _tipPercentage = 15;
  int _splitCount = 1;
  bool _roundUpTotal = false;
  bool _roundDownTotal = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
    _loadCurrency();
  }

  Future<void> _loadCurrency() async {
    final currency = await _settingsService.getCurrency();
    setState(() {
      _currency = currency;
    });
  }

  @override
  void dispose() {
    _billController.dispose();
    _taxController.dispose();
    _customTipController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  TipCalculation get _calculation => TipCalculation(
    billAmount: _billAmount,
    taxAmount: _taxAmount,
    tipPercentage: _tipPercentage,
    splitCount: _splitCount,
    roundUpTotal: _roundUpTotal,
    roundDownTotal: _roundDownTotal,
  );

  void _onBillChanged(String value) {
    setState(() {
      _billAmount = double.tryParse(value) ?? 0;
    });
    _saveCalculationDebounced();
  }

  void _onTaxChanged(String value) {
    setState(() {
      _taxAmount = double.tryParse(value) ?? 0;
    });
  }

  void _onTipSelected(double tip) {
    setState(() {
      _tipPercentage = tip;
      _customTipController.clear();
    });
  }

  void _onCustomTipChanged(String value) {
    final customTip = double.tryParse(value);
    if (customTip != null && customTip > 0) {
      setState(() {
        _tipPercentage = customTip;
      });
    }
  }

  void _onSplitChanged(int count) {
    setState(() {
      _splitCount = count;
    });
  }
  
  void _saveCalculationDebounced() {
    // Only save if bill amount is meaningful
    if (_billAmount > 0) {
      // In a real app we might debounce this, but local save is fast
      _historyService.saveCalculation(_billAmount, _tipPercentage, _calculation.totalAmount);
    }
  }
  
  void _onRoundUpChanged(bool value) {
    setState(() {
      _roundUpTotal = value;
      if (value) _roundDownTotal = false; // Mutually exclusive
    });
  }

  void _onRoundDownChanged(bool value) {
    setState(() {
      _roundDownTotal = value;
      if (value) _roundUpTotal = false; // Mutually exclusive
    });
  }

  void _resetCalculator() {
    setState(() {
      _billController.clear();
      _taxController.clear();
      _customTipController.clear();
      _billAmount = 0;
      _taxAmount = 0;
      _tipPercentage = 15;
      _splitCount = 1;
      _roundUpTotal = false;
      _roundDownTotal = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: widget.isDarkMode 
              ? AppTheme.darkGradient 
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.surfaceLight,
                    Colors.grey.shade200,
                  ],
                ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              slivers: [
                // App Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tip Calculator',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontSize: 24, // Reduced slightly to fit
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Calculate tips easily',
                                style: Theme.of(context).textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // History Button
                            IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const HistoryScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.history),
                              color: widget.isDarkMode ? Colors.white70 : Colors.black54,
                              tooltip: 'History',
                            ),
                            // Settings Button
                            IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SettingsScreen(
                                      onCurrencyChanged: (currency) {
                                        setState(() {
                                          _currency = currency;
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.settings),
                              color: widget.isDarkMode ? Colors.white70 : Colors.black54,
                              tooltip: 'Settings',
                            ),
                            // Reset Button
                            IconButton(
                              onPressed: _resetCalculator,
                              icon: Icon(
                                Icons.refresh,
                                color: widget.isDarkMode 
                                    ? Colors.white70 
                                    : Colors.black54,
                              ),
                              tooltip: 'Reset',
                            ),
                            // Theme Toggle
                            IconButton(
                              onPressed: widget.onThemeToggle,
                              icon: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                child: Icon(
                                  widget.isDarkMode 
                                      ? Icons.light_mode 
                                      : Icons.dark_mode,
                                  key: ValueKey(widget.isDarkMode),
                                  color: widget.isDarkMode 
                                      ? AppTheme.accentGold 
                                      : Colors.black54,
                                ),
                              ),
                              tooltip: widget.isDarkMode 
                                  ? 'Switch to Light Mode' 
                                  : 'Switch to Dark Mode',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Result Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: ResultCard(
                      calculation: _calculation,
                      currency: _currency,
                      onRoundUpChanged: _onRoundUpChanged,
                      onRoundDownChanged: _onRoundDownChanged,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 20),
                ),
                // Bill Input
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: BillInputCard(
                      controller: _billController,
                      taxController: _taxController,
                      currency: _currency,
                      onChanged: _onBillChanged,
                      onTaxChanged: _onTaxChanged,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 16),
                ),
                // Tip Selector
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: TipSelector(
                      selectedTip: _tipPercentage,
                      onTipSelected: _onTipSelected,
                      customController: _customTipController,
                      onCustomTipChanged: _onCustomTipChanged,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 16),
                ),
                // Split Selector
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: SplitSelector(
                      splitCount: _splitCount,
                      onSplitChanged: _onSplitChanged,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 40),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

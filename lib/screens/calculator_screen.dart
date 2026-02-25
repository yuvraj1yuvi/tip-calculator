import 'package:flutter/material.dart';
import '../models/tip_calculation.dart';
import '../theme/app_theme.dart';
import '../widgets/bill_input_card.dart';
import '../widgets/tip_selector.dart';
import '../widgets/split_selector.dart';
import '../widgets/result_card.dart';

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
  final TextEditingController _customTipController = TextEditingController();
  
  double _billAmount = 0;
  double _tipPercentage = 15;
  int _splitCount = 1;
  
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
  }

  @override
  void dispose() {
    _billController.dispose();
    _customTipController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  TipCalculation get _calculation => TipCalculation(
    billAmount: _billAmount,
    tipPercentage: _tipPercentage,
    splitCount: _splitCount,
  );

  void _onBillChanged(String value) {
    setState(() {
      _billAmount = double.tryParse(value) ?? 0;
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

  void _resetCalculator() {
    setState(() {
      _billController.clear();
      _customTipController.clear();
      _billAmount = 0;
      _tipPercentage = 15;
      _splitCount = 1;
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tip Calculator',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Calculate tips easily',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        Row(
                          children: [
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
                    child: ResultCard(calculation: _calculation),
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
                      onChanged: _onBillChanged,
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

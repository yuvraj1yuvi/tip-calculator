import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../theme/app_theme.dart';
import '../models/tip_calculation.dart';

class ResultCard extends StatelessWidget {
  final TipCalculation calculation;
  final String currency;
  final Function(bool) onRoundUpChanged;
  final Function(bool) onRoundDownChanged;

  const ResultCard({
    super.key,
    required this.calculation,
    required this.currency,
    required this.onRoundUpChanged,
    required this.onRoundDownChanged,
  });

  void _shareResult(BuildContext context) {
    String text = '🧾 Bill Split Details\n\n';
    text += 'Bill: $currency${calculation.billAmount.toStringAsFixed(2)}\n';
    if (calculation.taxAmount > 0) {
      text += 'Tax: $currency${calculation.taxAmount.toStringAsFixed(2)}\n';
    }
    text += 'Tip (${calculation.tipPercentage.toInt()}%): $currency${calculation.tipAmount.toStringAsFixed(2)}\n';
    text += '-----------------\n';
    text += 'Total: $currency${calculation.totalAmount.toStringAsFixed(2)}\n';
    
    if (calculation.splitCount > 1) {
      text += '-----------------\n';
      text += 'Split between ${calculation.splitCount} people\n';
      text += 'Pay Per Person: $currency${calculation.perPersonAmount.toStringAsFixed(2)}\n';
    }
    
    Share.share(text, subject: 'Bill Split Details');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Header Row with Share Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 48), // Balance for share icon
                Text(
                  calculation.splitCount > 1 ? 'Per Person' : 'Total Amount',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.ios_share, color: Colors.white),
                  onPressed: () => _shareResult(context),
                  tooltip: 'Share Split',
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Main Amount Display
            Text(
              '$currency${calculation.perPersonAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            
            // Rounding Toggles
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildRoundingChip(
                  label: 'Round Up',
                  isActive: calculation.roundUpTotal,
                  onTap: () => onRoundUpChanged(!calculation.roundUpTotal),
                ),
                const SizedBox(width: 12),
                _buildRoundingChip(
                  label: 'Round Down',
                  isActive: calculation.roundDownTotal,
                  onTap: () => onRoundDownChanged(!calculation.roundDownTotal),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            Container(
              height: 1,
              color: Colors.white.withOpacity(0.3),
            ),
            const SizedBox(height: 20),
            
            // Tip and Total Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildResultItem(
                  label: 'Tip',
                  value: '$currency${calculation.tipAmount.toStringAsFixed(2)}',
                ),
                Container(
                  width: 1,
                  height: 50,
                  color: Colors.white.withOpacity(0.3),
                ),
                _buildResultItem(
                  label: calculation.splitCount > 1 ? 'Total Bill' : 'Pre-Tip Bill',
                  value: '$currency${calculation.totalAmount.toStringAsFixed(2)}',
                ),
              ],
            ),
            // Bill Amount Info
            if (calculation.billAmount > 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  calculation.taxAmount > 0 
                      ? 'Bill: $currency${calculation.billAmount.toStringAsFixed(2)} + Tax: $currency${calculation.taxAmount.toStringAsFixed(2)}'
                      : 'Bill: $currency${calculation.billAmount.toStringAsFixed(2)} + ${calculation.tipPercentage.toInt()}% tip',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRoundingChip({required String label, required bool isActive, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.5)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isActive ? AppTheme.primaryGreen : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildResultItem({
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

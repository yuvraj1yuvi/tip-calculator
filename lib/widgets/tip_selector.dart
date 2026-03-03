import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TipSelector extends StatelessWidget {
  final double selectedTip;
  final Function(double) onTipSelected;
  final TextEditingController customController;
  final Function(String) onCustomTipChanged;

  const TipSelector({
    super.key,
    required this.selectedTip,
    required this.onTipSelected,
    required this.customController,
    required this.onCustomTipChanged,
  });

  static const List<double> presetTips = [10, 15, 18, 20, 25];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.percent,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Select Tip',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Preset Tip Buttons
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: presetTips.map((tip) {
                final isSelected = selectedTip == tip;
                String emoji = '';
                String label = '';
                
                if (tip == 10) { emoji = '😡'; label = 'Bad'; }
                else if (tip == 15) { emoji = '😐'; label = 'Okay'; }
                else if (tip == 18) { emoji = '🙂'; label = 'Good'; }
                else if (tip == 20) { emoji = '😍'; label = 'Great'; }
                else if (tip == 25) { emoji = '🤩'; label = 'Excellent'; }
                
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onTipSelected(tip),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected ? AppTheme.primaryGradient : null,
                          color: isSelected 
                              ? null 
                              : (isDark ? Colors.grey.shade800 : Colors.grey.shade100),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? Colors.transparent : Colors.transparent,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppTheme.primaryGreen.withOpacity(0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          children: [
                            Text(
                              emoji,
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${tip.toInt()}%',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isSelected 
                                    ? Colors.white 
                                    : (isDark ? Colors.white70 : Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            // Custom Tip Input
            Row(
              children: [
                Text(
                  'Custom:',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: customController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Enter %',
                      suffixText: '%',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: onCustomTipChanged,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

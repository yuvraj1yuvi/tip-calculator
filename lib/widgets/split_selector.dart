import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SplitSelector extends StatelessWidget {
  final int splitCount;
  final Function(int) onSplitChanged;

  const SplitSelector({
    super.key,
    required this.splitCount,
    required this.onSplitChanged,
  });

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
                    Icons.people,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Split Bill',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Decrease Button
                _buildCircleButton(
                  icon: Icons.remove,
                  onTap: splitCount > 1 
                      ? () => onSplitChanged(splitCount - 1) 
                      : null,
                  isDark: isDark,
                ),
                const SizedBox(width: 24),
                // Count Display
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryGreen.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '$splitCount',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                // Increase Button
                _buildCircleButton(
                  icon: Icons.add,
                  onTap: splitCount < 20 
                      ? () => onSplitChanged(splitCount + 1) 
                      : null,
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                splitCount == 1 ? 'person' : 'people',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback? onTap,
    required bool isDark,
  }) {
    final isDisabled = onTap == null;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isDisabled 
                ? (isDark ? Colors.grey.shade700 : Colors.grey.shade200)
                : (isDark ? Colors.grey.shade800 : Colors.grey.shade100),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: isDisabled 
                  ? Colors.transparent
                  : AppTheme.primaryGreen.withOpacity(0.5),
              width: 2,
            ),
          ),
          child: Icon(
            icon,
            color: isDisabled 
                ? Colors.grey 
                : AppTheme.primaryGreen,
            size: 24,
          ),
        ),
      ),
    );
  }
}

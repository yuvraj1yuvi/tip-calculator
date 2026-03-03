/// Tip Calculation Model
/// Handles all tip-related calculations with v2.0 features (tax, rounding)
class TipCalculation {
  final double billAmount; // This is the pre-tax amount if taxAmount > 0
  final double taxAmount;
  final double tipPercentage;
  final int splitCount;
  final bool roundUpTotal;
  final bool roundDownTotal;

  TipCalculation({
    required this.billAmount,
    this.taxAmount = 0.0,
    required this.tipPercentage,
    this.splitCount = 1,
    this.roundUpTotal = false,
    this.roundDownTotal = false,
  });

  /// Calculate the tip amount based purely on the base bill amount
  double get tipAmount => billAmount * (tipPercentage / 100);

  /// Calculate total bill including tip and tax
  double get rawTotal => billAmount + taxAmount + tipAmount;

  /// Calculate the final total applying rounding logic
  double get totalAmount {
    if (roundUpTotal && !roundDownTotal) {
      return rawTotal.ceilToDouble();
    } else if (roundDownTotal && !roundUpTotal) {
      return rawTotal.floorToDouble();
    }
    return rawTotal;
  }

  /// Calculate amount per person when splitting based on the rounded total
  double get perPersonAmount => splitCount > 0 ? totalAmount / splitCount : totalAmount;

  /// Calculate tip per person when splitting (for breakdown display)
  double get tipPerPerson => splitCount > 0 ? tipAmount / splitCount : tipAmount;
  
  /// Calculate tax per person when splitting (for breakdown display)
  double get taxPerPerson => splitCount > 0 ? taxAmount / splitCount : taxAmount;
}

/// Tip Calculation Model
/// Handles all tip-related calculations
class TipCalculation {
  final double billAmount;
  final double tipPercentage;
  final int splitCount;

  TipCalculation({
    required this.billAmount,
    required this.tipPercentage,
    this.splitCount = 1,
  });

  /// Calculate the tip amount
  double get tipAmount => billAmount * (tipPercentage / 100);

  /// Calculate total bill including tip
  double get totalAmount => billAmount + tipAmount;

  /// Calculate amount per person when splitting
  double get perPersonAmount => splitCount > 0 ? totalAmount / splitCount : totalAmount;

  /// Calculate tip per person when splitting
  double get tipPerPerson => splitCount > 0 ? tipAmount / splitCount : tipAmount;
}

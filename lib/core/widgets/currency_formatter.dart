/// Formats peso amounts cleanly for receipts and meal cards.
/// Whole-peso amounts omit `.00` (e.g. `₱85`), fractional amounts show 2 decimals (`₱85.50`).
String formatPeso(double amount) {
  final rounded = amount.roundToDouble();
  if ((amount - rounded).abs() < 0.005) {
    return '₱${rounded.toInt()}';
  }
  return '₱${amount.toStringAsFixed(2)}';
}

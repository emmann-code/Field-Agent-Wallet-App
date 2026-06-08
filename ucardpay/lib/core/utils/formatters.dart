// Helper to format amount (simple)
String formatNaira(int? amount) {
  if (amount == null) return '₦0';
  return '₦${amount.toString()}';
}

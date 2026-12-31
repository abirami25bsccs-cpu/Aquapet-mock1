class Validators {
  const Validators._();

  static String? requiredText(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? nonNegativeNumber(String? value, {String label = 'Value'}) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 0) return 'Enter a valid $label';
    return null;
  }

  static String? numberInRange(String? value, {required double min, required double max, required String label}) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    final parsed = double.tryParse(value.trim());
    if (parsed == null) return 'Enter a valid number';
    if (parsed < min || parsed > max) {
      final minText = min == min.roundToDouble() ? min.toStringAsFixed(0) : min.toStringAsFixed(1);
      final maxText = max == max.roundToDouble() ? max.toStringAsFixed(0) : max.toStringAsFixed(1);
      return '$label must be between $minText and $maxText';
    }
    return null;
  }
}

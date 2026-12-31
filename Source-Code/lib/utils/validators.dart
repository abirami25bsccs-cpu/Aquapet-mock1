class Validators {
  const Validators._();

  static String? requiredText(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) return ' is required';
    return null;
  }

  static String? nonNegativeNumber(String? value, {String label = 'Value'}) {
    if (value == null || value.trim().isEmpty) return ' is required';
    final parsed = double.tryParse(value);
    if (parsed == null || parsed < 0) return 'Enter a valid ';
    return null;
  }
}

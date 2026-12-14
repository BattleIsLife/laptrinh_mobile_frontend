String formatVndAmount(double amount) {
  final parts = amount.abs().toString().split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );
  final fraction = parts.length == 1 || parts[1].replaceAll('0', '').isEmpty
      ? ''
      : ',${parts[1]}';
  return '${amount < 0 ? '-' : ''}$whole$fraction';
}

String formatAmountForInput(double amount) {
  final raw = amount.toString();
  return raw.endsWith('.0') ? raw.substring(0, raw.length - 2) : raw;
}

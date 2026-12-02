/// 4500 devient « 4 500 F ».
String formatPrice(int value) {
  final spaced = value.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => '\u00A0',
      );
  return '$spaced F';
}
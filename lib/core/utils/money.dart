String formatCents(int cents) {
  final units = cents ~/ 100;
  final decimals = (cents % 100).toString().padLeft(2, '0');
  return '\$$units.$decimals';
}

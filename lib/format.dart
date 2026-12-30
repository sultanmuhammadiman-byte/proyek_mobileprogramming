// Mengubah angka menjadi format Rupiah, mis. 25000 -> "Rp 25.000".
String rupiah(int angka) {
  final s = angka.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
    buffer.write(s[i]);
  }
  return 'Rp ${buffer.toString()}';
}

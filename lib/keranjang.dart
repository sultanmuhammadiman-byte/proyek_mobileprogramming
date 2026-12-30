// Keranjang sederhana di memori (selama aplikasi berjalan).
final List<Map<String, dynamic>> keranjang = [];

void tambahKeKeranjang(Map<String, dynamic> menu, int qty) {
  final index = keranjang.indexWhere((item) => item['id'] == menu['id']);
  if (index >= 0) {
    keranjang[index]['qty'] = (keranjang[index]['qty'] as int) + qty;
  } else {
    keranjang.add({...menu, 'qty': qty});
  }
}

int get jumlahItemKeranjang =>
    keranjang.fold(0, (sum, item) => sum + (item['qty'] as int));

int get totalKeranjang => keranjang.fold(
      0,
      (sum, item) => sum + (item['harga'] as int) * (item['qty'] as int),
    );

class Pesanan {
  final int? id;
  final String namaPemesan;
  final String nomorKursi;
  final String menu;
  final int jumlah;
  final int total;
  final String metodeBayar;
  final String status;
  final String catatan;

  const Pesanan({
    this.id,
    required this.namaPemesan,
    required this.nomorKursi,
    required this.menu,
    required this.jumlah,
    required this.total,
    this.metodeBayar = 'Tunai',
    this.status = 'Diproses',
    this.catatan = '',
  });

  // Mengubah objek menjadi Map untuk disimpan ke SQLite.
  Map<String, dynamic> toMap() => {
        'id': id,
        'nama_pemesan': namaPemesan,
        'nomor_kursi': nomorKursi,
        'menu': menu,
        'jumlah': jumlah,
        'total': total,
        'metode_bayar': metodeBayar,
        'status': status,
        'catatan': catatan,
      };

  // Membuat objek dari hasil query database.
  factory Pesanan.fromMap(Map<String, dynamic> map) => Pesanan(
        id: map['id'] as int?,
        namaPemesan: map['nama_pemesan'] as String,
        nomorKursi: map['nomor_kursi'] as String,
        menu: map['menu'] as String,
        jumlah: map['jumlah'] as int,
        total: map['total'] as int,
        metodeBayar: map['metode_bayar'] as String,
        status: map['status'] as String,
        catatan: (map['catatan'] ?? '') as String,
      );
}

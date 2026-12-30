import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class Menu {
  final String nama, kategori, emoji, deskripsi;
  final int harga;
  const Menu(this.nama, this.kategori, this.emoji, this.harga, this.deskripsi);
}

const daftarMenu = [
  Menu(
    'Nasi Goreng',
    'Makanan',
    '🍛',
    30000,
    'Nasi goreng dengan telur dan ayam.',
  ),
  Menu('Nasi Rames', 'Makanan', '🍱', 28000, 'Nasi dengan lauk lengkap.'),
  Menu('Mie Instan', 'Makanan', '🍜', 15000, 'Mie kuah hangat dalam cup.'),
  Menu('Roti Cokelat', 'Camilan', '🍞', 12000, 'Roti lembut isi cokelat.'),
  Menu('Kopi Hitam', 'Minuman', '☕', 10000, 'Kopi panas teman perjalanan.'),
  Menu('Es Teh Manis', 'Minuman', '🥤', 8000, 'Teh manis dingin.'),
];

String rupiah(int n) =>
    'Rp ${n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}';

class Db {
  static Database? _db;
  static Future<Database> get db async => _db ??= await openDatabase(
    join(await getDatabasesPath(), 'kertajaya.db'),
    version: 1,
    onCreate: (d, v) => d.execute(
      'CREATE TABLE pesanan(id INTEGER PRIMARY KEY AUTOINCREMENT, menu TEXT, harga INTEGER, jumlah INTEGER, nama TEXT, gerbong INTEGER, kursi TEXT, bayar TEXT)',
    ),
  );
  static Future<List<Map<String, Object?>>> read() async =>
      (await db).query('pesanan', orderBy: 'id DESC');
  static Future<void> create(Map<String, Object?> data) async =>
      (await db).insert('pesanan', data);
  static Future<void> update(int id, Map<String, Object?> data) async =>
      (await db).update('pesanan', data, where: 'id = ?', whereArgs: [id]);
  static Future<void> delete(int id) async =>
      (await db).delete('pesanan', where: 'id = ?', whereArgs: [id]);
}

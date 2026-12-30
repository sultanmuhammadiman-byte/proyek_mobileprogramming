import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'pesanan.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'kertajaya.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pesanan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama_pemesan TEXT NOT NULL,
            nomor_kursi TEXT NOT NULL,
            menu TEXT NOT NULL,
            jumlah INTEGER NOT NULL,
            total INTEGER NOT NULL,
            metode_bayar TEXT NOT NULL,
            status TEXT NOT NULL,
            catatan TEXT
          )
        ''');
      },
    );
  }

  // CREATE
  Future<int> create(Pesanan pesanan) async {
    final db = await database;
    return db.insert('pesanan', pesanan.toMap());
  }

  // READ
  Future<List<Pesanan>> readAll() async {
    final db = await database;
    final rows = await db.query('pesanan', orderBy: 'id DESC');
    return rows.map((row) => Pesanan.fromMap(row)).toList();
  }

  // UPDATE
  Future<int> updateStatus(int id, String status) async {
    final db = await database;
    return db.update(
      'pesanan',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE
  Future<int> delete(int id) async {
    final db = await database;
    return db.delete('pesanan', where: 'id = ?', whereArgs: [id]);
  }
}

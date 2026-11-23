import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'akun.dart';

class DatabaseHalora {
  DatabaseHalora._();
  static final DatabaseHalora instance = DatabaseHalora._();

  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    final folder = await getDatabasesPath();
    _db = await openDatabase(
      join(folder, 'halora.db'),
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE akun (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nama TEXT NOT NULL,
          jenis TEXT NOT NULL,
          saldo INTEGER NOT NULL,
          warna INTEGER NOT NULL,
          diperbarui INTEGER NOT NULL
        )
      '''),
    );
    return _db!;
  }

  Future<List<Akun>> semuaAkun() async {
    final db = await _database;
    final baris = await db.query('akun', orderBy: 'id ASC');
    return baris.map(Akun.fromMap).toList();
  }

  Future<void> tambah(Akun akun) async {
    final db = await _database;
    await db.insert('akun', akun.toMap());
  }

  Future<void> ubah(Akun akun) async {
    final db = await _database;
    await db.update('akun', akun.toMap(),
        where: 'id = ?', whereArgs: [akun.id]);
  }

  Future<void> hapus(int id) async {
    final db = await _database;
    await db.delete('akun', where: 'id = ?', whereArgs: [id]);
  }
}
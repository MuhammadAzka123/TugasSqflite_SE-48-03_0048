import 'package:sqflite_app/data/database/db_helper.dart';
import 'package:sqflite_app/model/barang.dart';

class BarangDao {
  final DbHelper dbHelper;

  BarangDao({required this.dbHelper});

  static const _table = DbHelper.tableBarang;

  Future<int> insert(Barang barang) async {
    final db = await dbHelper.database;
    return db.insert(_table, barang.toMap());
  }

  Future<List<Barang>> getAll() async {
    final db = await dbHelper.database;
    final barang = await db.query(_table, orderBy: 'nama DESC');
    return barang.map(Barang.fromMap).toList();
  }

  Future<int> update(Barang barang) async {
    final db = await dbHelper.database;

    return db.update(
      _table,
      {'nama': barang.nama, 'harga': barang.harga, 'stok': barang.stok},
      where: 'id = ?',
      whereArgs: [barang.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await dbHelper.database;

    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}

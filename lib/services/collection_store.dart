import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';

abstract interface class CollectionStore {
  Future<List<Product>> load(String uid);
  Future<bool> contains(String uid, int productId);
  Future<void> save(String uid, Product product);
  Future<void> remove(String uid, int productId);
}

class SqliteCollectionStore implements CollectionStore {
  Future<Database>? _database;

  Future<Database> _open() async {
    try {
      return await (_database ??= _openDatabase());
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  Future<Database> _openDatabase() async {
    return openDatabase(
      path.join(await getDatabasesPath(), 'living_spaces.db'),
      version: 1,
      onCreate: (db, version) => db.execute(
        'CREATE TABLE collections ('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'user_id TEXT NOT NULL, product_id INTEGER NOT NULL, '
        'title TEXT NOT NULL, description TEXT NOT NULL, image_url TEXT NOT NULL, '
        'UNIQUE(user_id, product_id))',
      ),
    );
  }

  @override
  Future<List<Product>> load(String uid) async {
    final rows = await (await _open()).query(
      'collections',
      where: 'user_id = ?',
      whereArgs: [uid],
      orderBy: 'id DESC',
    );
    return rows
        .map(
          (row) => Product(
            id: row['product_id'] as int,
            title: row['title'] as String,
            description: row['description'] as String,
            thumbnail: row['image_url'] as String,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<bool> contains(String uid, int productId) async {
    final rows = await (await _open()).query(
      'collections',
      columns: ['id'],
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [uid, productId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  @override
  Future<void> save(String uid, Product product) async {
    await (await _open()).insert('collections', {
      'user_id': uid,
      'product_id': product.id,
      'title': product.title,
      'description': product.description,
      'image_url': product.thumbnail,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  @override
  Future<void> remove(String uid, int productId) async {
    await (await _open()).delete(
      'collections',
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [uid, productId],
    );
  }
}

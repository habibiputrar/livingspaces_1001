import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';

abstract interface class CollectionStore {
  Future<List<Product>> load(String uid);
  Future<bool> contains(String uid, int productId);
  Future<void> save(String uid, Product product);
  Future<void> remove(String uid, int productId);
  Future<void> clear(String uid);
  Future<Map<int, (String, int)>> metadata(String uid);
  Future<void> updateNote(String uid, int id, String note);
  Future<void> incrementUse(String uid, int id);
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
      version: 2,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE collections ADD COLUMN note TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            'ALTER TABLE collections ADD COLUMN use_count INTEGER NOT NULL DEFAULT 0',
          );
        }
      },
      onCreate: (db, version) => db.execute(
        'CREATE TABLE collections ('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'user_id TEXT NOT NULL, product_id INTEGER NOT NULL, '
        'title TEXT NOT NULL, description TEXT NOT NULL, image_url TEXT NOT NULL, '
        "note TEXT NOT NULL DEFAULT '', use_count INTEGER NOT NULL DEFAULT 0, "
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
  Future<Map<int, (String, int)>> metadata(String uid) async {
    final rows = await (await _open()).query(
      'collections',
      columns: ['product_id', 'note', 'use_count'],
      where: 'user_id = ?',
      whereArgs: [uid],
    );
    return {
      for (final row in rows)
        row['product_id'] as int: (
          row['note'] as String,
          row['use_count'] as int,
        ),
    };
  }

  @override
  Future<void> updateNote(String uid, int id, String note) async {
    await (await _open()).update(
      'collections',
      {'note': note},
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [uid, id],
    );
  }

  @override
  Future<void> incrementUse(String uid, int id) async {
    await (await _open()).rawUpdate(
      'UPDATE collections SET use_count = use_count + 1 WHERE user_id = ? AND product_id = ?',
      [uid, id],
    );
  }

  @override
  Future<void> clear(String uid) async {
    await (await _open()).delete(
      'collections',
      where: 'user_id = ?',
      whereArgs: [uid],
    );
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

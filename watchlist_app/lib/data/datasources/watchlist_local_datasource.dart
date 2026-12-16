import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../models/watchlist_item.dart';

class WatchlistLocalDataSource {
  static const String _dbName = 'watchlist.db';
  static const String _tableName = 'watchlist_items';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            type TEXT NOT NULL,
            genre TEXT NOT NULL,
            status TEXT NOT NULL,
            rating REAL
          )
        ''');
      },
    );
  }

  Future<List<WatchlistItem>> getItems() async {
    final db = await database;
    final maps = await db.query(_tableName, orderBy: 'title ASC');
    return maps.map((map) => WatchlistItem.fromMap(map)).toList();
  }

  Future<void> insertItem(WatchlistItem item) async {
    final db = await database;
    await db.insert(
      _tableName,
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateItem(WatchlistItem item) async {
    final db = await database;
    await db.update(
      _tableName,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deleteItem(String id) async {
    final db = await database;
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

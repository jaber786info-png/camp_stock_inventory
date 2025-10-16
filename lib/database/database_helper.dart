import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/entry.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('inventory.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE entries(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        camp TEXT NOT NULL,
        entryBy TEXT NOT NULL,
        entryDate TEXT NOT NULL,
        inventoryType TEXT NOT NULL,
        warehouse TEXT,
        supplier TEXT,
        po TEXT,
        grn TEXT,
        synced INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entryId INTEGER NOT NULL,
        category TEXT NOT NULL,
        name TEXT NOT NULL,
        unit TEXT NOT NULL,
        code TEXT NOT NULL,
        quantity REAL NOT NULL,
        description TEXT,
        FOREIGN KEY (entryId) REFERENCES entries (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<int> insertEntry(Entry entry) async {
    final db = await database;
    final entryId = await db.insert('entries', entry.toMap());

    for (var item in entry.items) {
      await db.insert('items', item.toMap()..['entryId'] = entryId);
    }

    return entryId;
  }

  Future<List<Entry>> getEntries({String? search, String? filter}) async {
    final db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (search != null && search.isNotEmpty) {
      whereClause =
          'WHERE camp LIKE ? OR entryBy LIKE ? OR inventoryType LIKE ?';
      whereArgs = ['%$search%', '%$search%', '%$search%'];
    }

    if (filter != null && filter.isNotEmpty) {
      if (whereClause.isEmpty) {
        whereClause = 'WHERE inventoryType = ?';
        whereArgs = [filter];
      } else {
        whereClause += ' AND inventoryType = ?';
        whereArgs.add(filter);
      }
    }

    final entryMaps = await db.rawQuery(
      'SELECT * FROM entries $whereClause ORDER BY createdAt DESC',
      whereArgs,
    );

    List<Entry> entries = [];
    for (var entryMap in entryMaps) {
      final itemMaps = await db.query(
        'items',
        where: 'entryId = ?',
        whereArgs: [entryMap['id']],
      );

      final items = itemMaps.map((map) => Item.fromMap(map)).toList();
      entries.add(Entry.fromMap(entryMap, items));
    }

    return entries;
  }

  Future<Entry?> getEntry(int id) async {
    final db = await database;
    final entryMaps = await db.query(
      'entries',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (entryMaps.isEmpty) return null;

    final itemMaps = await db.query(
      'items',
      where: 'entryId = ?',
      whereArgs: [id],
    );

    final items = itemMaps.map((map) => Item.fromMap(map)).toList();
    return Entry.fromMap(entryMaps.first, items);
  }

  Future<List<Entry>> getUnsyncedEntries() async {
    final db = await database;
    final entryMaps = await db.query(
      'entries',
      where: 'synced = ?',
      whereArgs: [0],
    );

    List<Entry> entries = [];
    for (var entryMap in entryMaps) {
      final itemMaps = await db.query(
        'items',
        where: 'entryId = ?',
        whereArgs: [entryMap['id']],
      );

      final items = itemMaps.map((map) => Item.fromMap(map)).toList();
      entries.add(Entry.fromMap(entryMap, items));
    }

    return entries;
  }

  Future<int> updateEntrySyncStatus(int id, bool synced) async {
    final db = await database;
    return await db.update(
      'entries',
      {'synced': synced ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteEntry(int id) async {
    final db = await database;
    await db.delete('items', where: 'entryId = ?', whereArgs: [id]);
    return await db.delete('entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, int>> getSyncStats() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        COUNT(*) as total,
        SUM(CASE WHEN synced = 1 THEN 1 ELSE 0 END) as synced,
        SUM(CASE WHEN synced = 0 THEN 1 ELSE 0 END) as unsynced
      FROM entries
    ''');

    return {
      'total': result.first['total'] as int,
      'synced': result.first['synced'] as int,
      'unsynced': result.first['unsynced'] as int,
    };
  }

  Future close() async {
    final db = await database;
    db.close();
  }
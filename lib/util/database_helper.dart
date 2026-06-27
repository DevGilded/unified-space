import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // 1. Create a Singleton instance
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // 2. Open the connection
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('unispace.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // I incremented the version to 2.
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // 3. Define the Schema (Your Tables)
  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';

    // TEXT can be used for timestamps (saving them as ISO8601 strings) or just formatted strings.
    const timestampType = 'TEXT NOT NULL';

    // Creating the newly structured Journal Table
    await db.execute('''
    CREATE TABLE journal_entries (
      id $idType,
      title $textType,
      content $textType,
      mood $textType,
      tags $textType,
      created_at $timestampType,
      updated_at $timestampType
    )
    ''');
  }

  // 4. Handle Schema Changes
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // If the user has the old database, delete the old table and build the new one
      await db.execute('DROP TABLE IF EXISTS journal_entries');
      await _createDB(db, newVersion);
    }
  }

  // --- CRUD OPERATIONS FOR JOURNAL ---

  // Create
  Future<int> insertJournalEntry(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('journal_entries', row);
  }

  // Read All
  Future<List<Map<String, dynamic>>> readAllJournalEntries() async {
    final db = await instance.database;
    // Order by created_at descending so the newest entries are at the top
    return await db.query('journal_entries', orderBy: 'created_at DESC');
  }

  // Read Single Entry
  Future<Map<String, dynamic>?> readJournalEntry(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'journal_entries',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return maps.first;
    } else {
      return null;
    }
  }

  // Update
  Future<int> updateJournalEntry(Map<String, dynamic> row) async {
    final db = await instance.database;
    int id = row['id'];
    return await db.update(
      'journal_entries',
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete
  Future<int> deleteJournalEntry(int id) async {
    final db = await instance.database;
    return await db.delete('journal_entries', where: 'id = ?', whereArgs: [id]);
  }
}

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('buku_kampus.db');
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

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE books_cache (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        year INTEGER,
        cover_url TEXT,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE reading_list (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id TEXT NOT NULL UNIQUE,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        year INTEGER,
        cover_url TEXT,
        status TEXT NOT NULL,
        added_at TEXT NOT NULL
      )
    ''');
  }

  // Menyimpan buku ke cache
  Future<void> insertBookCache(Map<String, dynamic> book) async {
    final db = await database;

    await db.insert(
      'books_cache',
      book,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Mengambil semua buku dari cache
  Future<List<Map<String, dynamic>>> getCachedBooks() async {
    final db = await database;

    return await db.query('books_cache');
  }

  // Menambahkan buku ke daftar bacaan
  Future<void> insertReadingList(Map<String, dynamic> book) async {
    final db = await database;

    await db.insert(
      'reading_list',
      book,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Mengambil daftar bacaan
  Future<List<Map<String, dynamic>>> getReadingList() async {
    final db = await database;

    return await db.query(
      'reading_list',
      orderBy: 'added_at DESC',
    );
  }

  // Mengubah status membaca
  Future<void> updateReadingStatus(
    String bookId,
    String status,
  ) async {
    final db = await database;

    await db.update(
      'reading_list',
      {'status': status},
      where: 'book_id = ?',
      whereArgs: [bookId],
    );
  }

  // Menghapus buku dari daftar bacaan
  Future<void> deleteReadingList(String bookId) async {
    final db = await database;

    await db.delete(
      'reading_list',
      where: 'book_id = ?',
      whereArgs: [bookId],
    );
  }
}
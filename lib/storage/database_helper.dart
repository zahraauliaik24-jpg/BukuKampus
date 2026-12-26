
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
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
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

    await _createBookNotesTable(db);
  }

  // Migrasi database dari versi lama.
  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createBookNotesTable(db);
    }
  }

  // Membuat tabel catatan buku.
  Future<void> _createBookNotesTable(Database db) async {
    await db.execute('''
      CREATE TABLE book_notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id TEXT NOT NULL,
        book_title TEXT NOT NULL,
        note TEXT NOT NULL,
        created_at TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending'
      )
    ''');
  }

  // ==============================
  // BOOK CACHE
  // ==============================

  Future<void> insertBookCache(Map<String, dynamic> book) async {
    final db = await database;

    await db.insert(
      'books_cache',
      book,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getCachedBooks() async {
    final db = await database;

    return await db.query('books_cache');
  }

  // ==============================
  // READING LIST
  // ==============================

  Future<void> insertReadingList(Map<String, dynamic> book) async {
    final db = await database;

    await db.insert(
      'reading_list',
      book,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getReadingList() async {
    final db = await database;

    return await db.query(
      'reading_list',
      orderBy: 'added_at DESC',
    );
  }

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

  Future<void> deleteReadingList(String bookId) async {
    final db = await database;

    await db.delete(
      'reading_list',
      where: 'book_id = ?',
      whereArgs: [bookId],
    );
  }

  // ==============================
  // BOOK NOTES / DRAFTS
  // ==============================

  // Menambahkan catatan buku.
  Future<int> insertBookNote(Map<String, dynamic> note) async {
    final db = await database;

    return await db.insert(
      'book_notes',
      note,
    );
  }

  // Mengambil semua catatan buku.
  Future<List<Map<String, dynamic>>> getBookNotes() async {
    final db = await database;

    return await db.query(
      'book_notes',
      orderBy: 'created_at DESC',
    );
  }

  // Mengambil catatan yang belum tersinkronisasi.
  Future<List<Map<String, dynamic>>> getPendingBookNotes() async {
    final db = await database;

    return await db.query(
      'book_notes',
      where: 'sync_status = ?',
      whereArgs: ['pending'],
      orderBy: 'created_at ASC',
    );
  }

  // Mengambil catatan berdasarkan ID buku.
  Future<List<Map<String, dynamic>>> getNotesByBook(
    String bookId,
  ) async {
    final db = await database;

    return await db.query(
      'book_notes',
      where: 'book_id = ?',
      whereArgs: [bookId],
      orderBy: 'created_at DESC',
    );
  }

  // Mengubah isi catatan.
  Future<void> updateBookNote(
    int id,
    String note,
  ) async {
    final db = await database;

    await db.update(
      'book_notes',
      {
        'note': note,
        'sync_status': 'pending',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Mengubah status sinkronisasi.
  Future<void> updateNoteSyncStatus(
    int id,
    String status,
  ) async {
    final db = await database;

    await db.update(
      'book_notes',
      {'sync_status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Menghapus catatan.
  Future<void> deleteBookNote(int id) async {
    final db = await database;

    await db.delete(
      'book_notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

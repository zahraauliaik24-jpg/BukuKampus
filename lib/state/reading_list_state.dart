import 'package:flutter/material.dart';

import '../models/book.dart';
import '../models/reading_list_item.dart';
import '../storage/database_helper.dart';

class ReadingListState extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  final List<ReadingListItem> _items = [];

  bool _isLoading = false;

  List<ReadingListItem> get items => List.unmodifiable(_items);

  bool get isLoading => _isLoading;

  List<ReadingListItem> get wantToRead {
    return _items
        .where((item) => item.status == ReadingStatus.wantToRead)
        .toList();
  }

  List<ReadingListItem> get currentlyReading {
    return _items
        .where((item) => item.status == ReadingStatus.currentlyReading)
        .toList();
  }

  List<ReadingListItem> get finished {
    return _items
        .where((item) => item.status == ReadingStatus.finished)
        .toList();
  }

  // Mengubah data buku menjadi format SQLite
  Map<String, dynamic> _bookToMap(ReadingListItem item) {
    return {
      'book_id': item.book.id,
      'title': item.book.title,
      'author': item.book.author,
      'year': item.book.year,
      'cover_url': item.book.coverUrl,
      'status': item.status.name,
      'added_at': item.addedAt.toIso8601String(),
    };
  }

  // Mengambil daftar bacaan dari SQLite
  Future<void> loadReadingList() async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _database.getReadingList();

      _items.clear();

      for (final row in data) {
        final book = Book(
          id: row['book_id'] as String,
          title: row['title'] as String,
          author: row['author'] as String,
          year: row['year'] as int?,
          coverUrl: row['cover_url'] as String?,
        );

        _items.add(
          ReadingListItem(
            id: row['id'] as int,
            book: book,
            status: ReadingStatus.values.firstWhere(
              (status) => status.name == row['status'],
              orElse: () => ReadingStatus.wantToRead,
            ),
            addedAt: DateTime.parse(row['added_at'] as String),
          ),
        );
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menambahkan buku
  Future<void> addBook(Book book) async {
    final alreadyExists = isBookSaved(book.id);

    if (alreadyExists) return;

    final item = ReadingListItem(
      book: book,
      status: ReadingStatus.wantToRead,
      addedAt: DateTime.now(),
    );

    await _database.insertReadingList(_bookToMap(item));

    _items.add(item);
    notifyListeners();
  }

  // Menghapus buku
  Future<void> removeBook(String bookId) async {
    await _database.deleteReadingList(bookId);

    _items.removeWhere(
      (item) => item.book.id == bookId,
    );

    notifyListeners();
  }

  // Mengubah status membaca
  Future<void> updateStatus(
    String bookId,
    ReadingStatus newStatus,
  ) async {
    await _database.updateReadingStatus(
      bookId,
      newStatus.name,
    );

    final index = _items.indexWhere(
      (item) => item.book.id == bookId,
    );

    if (index == -1) return;

    _items[index] = _items[index].copyWith(
      status: newStatus,
    );

    notifyListeners();
  }

  // Memeriksa buku yang sudah disimpan
  bool isBookSaved(String bookId) {
    return _items.any(
      (item) => item.book.id == bookId,
    );
  }
}
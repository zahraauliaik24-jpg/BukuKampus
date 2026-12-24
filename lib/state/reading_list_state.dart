import 'package:flutter/material.dart';

import '../models/book.dart';
import '../models/reading_list_item.dart';

class ReadingListState extends ChangeNotifier {
  final List<ReadingListItem> _items = [];

  List<ReadingListItem> get items => List.unmodifiable(_items);

  // Mengambil buku berdasarkan status membaca
  List<ReadingListItem> get wantToRead {
    return _items
        .where((item) => item.status == ReadingStatus.wantToRead)
        .toList();
  }

  List<ReadingListItem> get currentlyReading {
    return _items
        .where(
          (item) => item.status == ReadingStatus.currentlyReading,
        )
        .toList();
  }

  List<ReadingListItem> get finished {
    return _items
        .where((item) => item.status == ReadingStatus.finished)
        .toList();
  }

  // Menambahkan buku ke daftar bacaan
  void addBook(Book book) {
    final alreadyExists = _items.any(
      (item) => item.book.id == book.id,
    );

    if (alreadyExists) return;

    _items.add(
      ReadingListItem(
        book: book,
        status: ReadingStatus.wantToRead,
        addedAt: DateTime.now(),
      ),
    );

    notifyListeners();
  }

  // Menghapus buku dari daftar bacaan
  void removeBook(String bookId) {
    _items.removeWhere(
      (item) => item.book.id == bookId,
    );

    notifyListeners();
  }

  // Mengubah status membaca buku
  void updateStatus(
    String bookId,
    ReadingStatus newStatus,
  ) {
    final index = _items.indexWhere(
      (item) => item.book.id == bookId,
    );

    if (index == -1) return;

    _items[index] = _items[index].copyWith(
      status: newStatus,
    );

    notifyListeners();
  }

  // Memeriksa apakah buku sudah ada di daftar
  bool isBookSaved(String bookId) {
    return _items.any(
      (item) => item.book.id == bookId,
    );
  }
}
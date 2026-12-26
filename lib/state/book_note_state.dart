
import 'package:flutter/material.dart';

import '../models/book_note.dart';
import '../storage/database_helper.dart';

class BookNoteState extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<BookNote> _notes = [];
  bool _isLoading = false;

  List<BookNote> get notes => List.unmodifiable(_notes);
  bool get isLoading => _isLoading;

  // Mengambil semua catatan dari SQLite.
  Future<void> loadNotes() async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _database.getBookNotes();

      _notes = data
          .map((row) => BookNote.fromMap(row))
          .toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mengambil catatan berdasarkan buku.
  List<BookNote> getNotesByBook(String bookId) {
    return _notes
        .where((item) => item.bookId == bookId)
        .toList();
  }

  // Menambahkan catatan baru.
  Future<void> addNote({
    required String bookId,
    required String bookTitle,
    required String note,
  }) async {
    if (note.trim().isEmpty) return;

    final newNote = BookNote(
      bookId: bookId,
      bookTitle: bookTitle,
      note: note.trim(),
      createdAt: DateTime.now(),
    );

    final id = await _database.insertBookNote(
      newNote.toMap(),
    );

    _notes.insert(
      0,
      newNote.copyWith(id: id),
    );

    notifyListeners();
  }

  // Mengubah catatan.
  Future<void> updateNote(int id, String note) async {
    if (note.trim().isEmpty) return;

    await _database.updateBookNote(id, note.trim());

    final index = _notes.indexWhere((item) => item.id == id);

    if (index != -1) {
      _notes[index] = _notes[index].copyWith(
        note: note.trim(),
        syncStatus: 'pending',
      );
      notifyListeners();
    }
  }

  // Menghapus catatan.
  Future<void> deleteNote(int id) async {
    await _database.deleteBookNote(id);

    _notes.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}

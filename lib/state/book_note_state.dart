
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/book_note.dart';
import '../services/auth_service.dart';
import '../storage/database_helper.dart';

class BookNoteState extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<BookNote> _notes = [];
  bool _isLoading = false;
  bool _isSyncing = false;

  List<BookNote> get notes => List.unmodifiable(_notes);
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;

  // Koleksi Firestore berdasarkan UID pengguna.
  CollectionReference<Map<String, dynamic>>? get _userNotesCollection {
    final uid = _authService.currentUserId;

    if (uid == null) return null;

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('book_notes');
  }

  // Mengambil semua catatan dari SQLite.
  Future<void> loadNotes() async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _database.getBookNotes();

      _notes = data
          .map((row) => BookNote.fromMap(row))
          .toList();

      // Mengambil catatan dari Firestore.
      await fetchNotesFromFirestore();

      // Mengirim catatan yang masih pending.
      await syncPendingNotes();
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

    await syncPendingNotes();
  }

  // Mengubah catatan.
  Future<void> updateNote(int id, String note) async {
    if (note.trim().isEmpty) return;

    await _database.updateBookNote(id, note.trim());

    final index = _notes.indexWhere(
      (item) => item.id == id,
    );

    if (index != -1) {
      _notes[index] = _notes[index].copyWith(
        note: note.trim(),
        syncStatus: 'pending',
      );

      notifyListeners();
    }

    await syncPendingNotes();
  }

  // Menghapus catatan dari SQLite.
  Future<void> deleteNote(int id) async {
    await _database.deleteBookNote(id);

    _notes.removeWhere(
      (item) => item.id == id,
    );

    notifyListeners();
  }

  // Mengirim catatan pending ke Firestore.
  Future<void> syncPendingNotes() async {
    final collection = _userNotesCollection;

    if (collection == null || _isSyncing) return;

    _isSyncing = true;
    notifyListeners();

    try {
      final pendingNotes =
          await _database.getPendingBookNotes();

      for (final row in pendingNotes) {
        final note = BookNote.fromMap(row);

        if (note.id == null) continue;

        await collection.doc(note.id.toString()).set({
          'local_id': note.id,
          'book_id': note.bookId,
          'book_title': note.bookTitle,
          'note': note.note,
          'created_at': Timestamp.fromDate(note.createdAt),
          'user_id': _authService.currentUserId,
        });

        await _database.updateNoteSyncStatus(
          note.id!,
          'synced',
        );

        final index = _notes.indexWhere(
          (item) => item.id == note.id,
        );

        if (index != -1) {
          _notes[index] = _notes[index].copyWith(
            syncStatus: 'synced',
          );
        }
      }
    } catch (e) {
      debugPrint('Sinkronisasi catatan gagal: $e');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  // Mengambil catatan dari Firestore ke SQLite.
  Future<void> fetchNotesFromFirestore() async {
    final collection = _userNotesCollection;

    if (collection == null) return;

    try {
      final snapshot = await collection.get();

      for (final document in snapshot.docs) {
        final data = document.data();

        final timestamp = data['created_at'] as Timestamp?;

        if (timestamp == null) continue;

        final newNote = BookNote(
          bookId: data['book_id'] as String,
          bookTitle: data['book_title'] as String,
          note: data['note'] as String,
          createdAt: timestamp.toDate(),
          syncStatus: 'synced',
        );

        // Memeriksa catatan yang sudah ada di SQLite.
        final existingNotes =
            await _database.getBookNotes();

        final alreadyExists = existingNotes.any(
          (row) =>
              row['book_id'] == newNote.bookId &&
              row['created_at'] ==
                  newNote.createdAt.toIso8601String(),
        );

        if (alreadyExists) continue;

        final id = await _database.insertBookNote({
          ...newNote.toMap(),
          'sync_status': 'synced',
        });

        _notes.insert(
          0,
          newNote.copyWith(id: id),
        );
      }

      notifyListeners();
    } catch (e) {
      debugPrint(
        'Gagal mengambil catatan Firestore: $e',
      );
    }
  }
}

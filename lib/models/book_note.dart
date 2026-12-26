
class BookNote {
  final int? id;
  final String bookId;
  final String bookTitle;
  final String note;
  final DateTime createdAt;
  final String syncStatus;

  const BookNote({
    this.id,
    required this.bookId,
    required this.bookTitle,
    required this.note,
    required this.createdAt,
    this.syncStatus = 'pending',
  });

  // Mengubah data SQLite menjadi objek BookNote.
  factory BookNote.fromMap(Map<String, dynamic> map) {
    return BookNote(
      id: map['id'] as int?,
      bookId: map['book_id'] as String,
      bookTitle: map['book_title'] as String,
      note: map['note'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      syncStatus: map['sync_status'] as String? ?? 'pending',
    );
  }

  // Mengubah objek BookNote menjadi data SQLite.
  Map<String, dynamic> toMap() {
    return {
      'book_id': bookId,
      'book_title': bookTitle,
      'note': note,
      'created_at': createdAt.toIso8601String(),
      'sync_status': syncStatus,
    };
  }

  BookNote copyWith({
    int? id,
    String? bookId,
    String? bookTitle,
    String? note,
    DateTime? createdAt,
    String? syncStatus,
  }) {
    return BookNote(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      bookTitle: bookTitle ?? this.bookTitle,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}


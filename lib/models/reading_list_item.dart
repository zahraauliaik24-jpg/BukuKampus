
import 'book.dart';

enum ReadingStatus {
  wantToRead,
  currentlyReading,
  finished,
}

class ReadingListItem {
  final int? id;
  final Book book;
  final ReadingStatus status;
  final DateTime addedAt;

  const ReadingListItem({
    this.id,
    required this.book,
    this.status = ReadingStatus.wantToRead,
    required this.addedAt,
  });

  ReadingListItem copyWith({
    int? id,
    Book? book,
    ReadingStatus? status,
    DateTime? addedAt,
  }) {
    return ReadingListItem(
      id: id ?? this.id,
      book: book ?? this.book,
      status: status ?? this.status,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}

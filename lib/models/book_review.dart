class BookReview {
  final String id;
  final String bookId;
  final String userId;
  final String reviewerName;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const BookReview({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory BookReview.fromJson(Map<String, dynamic> json) {
    return BookReview(
      id: json['id']?.toString() ?? '',
      bookId: json['book_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      reviewerName: json['reviewer_name']?.toString() ?? 'Mahasiswa',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      comment: json['comment']?.toString() ?? '',
      createdAt: DateTime.tryParse(
            json['created_at']?.toString() ?? '',
          ) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'user_id': userId,
      'reviewer_name': reviewerName,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
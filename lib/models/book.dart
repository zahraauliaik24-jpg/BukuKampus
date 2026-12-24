
class Book {
  final String id;
  final String title;
  final String author;
  final int? year;
  final String? coverUrl;
  final String? description;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.year,
    this.coverUrl,
    this.description,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final authors = json['author_name'] as List?;

    return Book(
      id: json['key']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Judul tidak tersedia',
      author: authors != null && authors.isNotEmpty
          ? authors.first.toString()
          : 'Penulis tidak diketahui',
      year: json['first_publish_year'] is int
          ? json['first_publish_year'] as int
          : null,
      coverUrl: json['cover_i'] != null
          ? 'https://covers.openlibrary.org/b/id/${json['cover_i']}-M.jpg'
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': id,
      'title': title,
      'author_name': [author],
      'first_publish_year': year,
      'cover_url': coverUrl,
      'description': description,
    };
  }
}

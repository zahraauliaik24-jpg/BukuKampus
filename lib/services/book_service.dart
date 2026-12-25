import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/book.dart';

class BookService {
  static const String _baseUrl =
      'https://openlibrary.org/search.json';

  Future<List<Book>> searchBooks(String query) async {
    if (query.trim().isEmpty) return [];

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'q': query.trim(),
        'limit': '20',
      },
    );

    try {
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            jsonDecode(response.body);

        final List<dynamic> results = data['docs'] ?? [];

        return results
            .map(
              (item) => Book.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList();
      } else {
        throw Exception(
          'Gagal mengambil data buku. '
          'Kode: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw Exception('Koneksi terlalu lama. Coba lagi.');
    } on http.ClientException {
      throw Exception('Tidak dapat terhubung ke server.');
    } on FormatException {
      throw Exception('Format data dari server tidak valid.');
    }
  }

  // Urutan sumber: works -> edisi -> Google Books -> ringkasan otomatis
  Future<Book> getBookDetail(Book book) async {
    Map<String, dynamic>? work;
    String? description;

    if (book.id.startsWith('/works/')) {
      work = await _getJson(
        Uri.parse('https://openlibrary.org${book.id}.json'),
      );
      if (work != null) {
        description = Book.fromDetailJson(book, work).description;
      }

      if (_isEmpty(description)) {
        final editions = await _getJson(
          Uri.parse('https://openlibrary.org${book.id}/editions.json'),
        );
        for (final item in editions?['entries'] as List? ?? []) {
          description =
              Book.fromDetailJson(book, item as Map<String, dynamic>)
                  .description;
          if (!_isEmpty(description)) break;
        }
      }
    }

    if (_isEmpty(description)) {
      description = await _getGoogleDescription(book);
    }

    if (_isEmpty(description)) {
      description = _makeSummary(book, work);
    }

    return Book.fromDetailJson(book, {'description': description});
  }

  bool _isEmpty(String? text) => text == null || text.trim().isEmpty;

  Future<Map<String, dynamic>?> _getJson(Uri uri) async {
    try {
      final response =
          await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _getGoogleDescription(Book book) async {
    final data = await _getJson(
      Uri.https('www.googleapis.com', '/books/v1/volumes', {
        'q': 'intitle:"${book.title}" inauthor:"${book.author}"',
        'maxResults': '5',
      }),
    );

    for (final item in data?['items'] as List? ?? []) {
      final info = item['volumeInfo'];
      final title = info?['title']?.toString().toLowerCase();

      // Hanya terima judul yang sama, agar deskripsi tidak tertukar
      if (title == book.title.toLowerCase() &&
          info['description'] != null) {
        return info['description'].toString();
      }
    }
    return null;
  }

  String _makeSummary(Book book, Map<String, dynamic>? work) {
    final year =
        book.year != null ? ', pertama terbit tahun ${book.year}' : '';
    final subjects =
        (work?['subjects'] as List? ?? []).take(5).join(', ');
    final topic = subjects.isEmpty ? '' : ' Topik: $subjects.';

    return '${book.title} adalah buku karya ${book.author}$year.$topic';
  }

  String getBookPageUrl(Book book) {
    return 'https://openlibrary.org${book.id}';
  }
}
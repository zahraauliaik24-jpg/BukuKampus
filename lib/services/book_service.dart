
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/book.dart';

class BookService {
  static const String _baseUrl =
      'https://openlibrary.org/search.json';

  // ==========================================
  // 1. PENCARIAN BUKU BERDASARKAN JUDUL
  // ==========================================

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

  // ==========================================
  // 2. VALIDASI ISBN
  // ==========================================

  bool isValidIsbn(String isbn) {
    final cleanIsbn =
        isbn.replaceAll(RegExp(r'[^0-9Xx]'), '').toUpperCase();

    // Validasi ISBN-13
    if (cleanIsbn.length == 13 &&
        RegExp(r'^\d{13}$').hasMatch(cleanIsbn)) {
      int sum = 0;

      for (int i = 0; i < 12; i++) {
        sum += int.parse(cleanIsbn[i]) *
            (i.isEven ? 1 : 3);
      }

      final checkDigit = (10 - (sum % 10)) % 10;

      return checkDigit == int.parse(cleanIsbn[12]);
    }

    // Validasi ISBN-10
    if (cleanIsbn.length == 10 &&
        RegExp(r'^\d{9}[\dX]$').hasMatch(cleanIsbn)) {
      int sum = 0;

      for (int i = 0; i < 10; i++) {
        final value = cleanIsbn[i] == 'X'
            ? 10
            : int.parse(cleanIsbn[i]);

        sum += value * (10 - i);
      }

      return sum % 11 == 0;
    }

    return false;
  }

  // ==========================================
  // 3. PENCARIAN BUKU BERDASARKAN ISBN
  // ==========================================

  Future<List<Book>> searchBookByIsbn(String isbn) async {
    final cleanIsbn =
        isbn.replaceAll(RegExp(r'[^0-9Xx]'), '').toUpperCase();

    if (cleanIsbn.isEmpty) return [];

    if (!isValidIsbn(cleanIsbn)) {
      throw Exception(
        'Nomor ISBN tidak valid. '
        'Silakan scan ulang barcode buku.',
      );
    }

    // Sumber pertama: Open Library
    final openLibraryResults =
        await _searchOpenLibraryByIsbn(cleanIsbn);

    if (openLibraryResults.isNotEmpty) {
      return openLibraryResults;
    }

    // Sumber kedua: Google Books
    final googleResults =
        await _searchGoogleBooksByIsbn(cleanIsbn);

    if (googleResults.isNotEmpty) {
      return googleResults;
    }

    return [];
  }

  // ==========================================
  // 4. PENCARIAN ISBN DI OPEN LIBRARY
  // ==========================================

  Future<List<Book>> _searchOpenLibraryByIsbn(
    String isbn,
  ) async {
    try {
      final uri = Uri.https(
        'openlibrary.org',
        '/search.json',
        {
          'isbn': isbn,
          'limit': '10',
        },
      );

      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return [];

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
    } catch (_) {
      return [];
    }
  }

  // ==========================================
  // 5. PENCARIAN ISBN DI GOOGLE BOOKS
  // ==========================================

  Future<List<Book>> _searchGoogleBooksByIsbn(
    String isbn,
  ) async {
    try {
      final uri = Uri.https(
        'www.googleapis.com',
        '/books/v1/volumes',
        {
          'q': 'isbn:$isbn',
          'maxResults': '10',
        },
      );

      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return [];

      final Map<String, dynamic> data =
          jsonDecode(response.body);

      final List<dynamic> items = data['items'] ?? [];

      return items.map<Book>((item) {
        final info =
            item['volumeInfo'] as Map<String, dynamic>? ?? {};

        final authors = info['authors'] as List?;

        final publishedDate =
            info['publishedDate']?.toString();

        int? year;

        if (publishedDate != null &&
            publishedDate.length >= 4) {
          year = int.tryParse(publishedDate.substring(0, 4));
        }

        String? coverUrl =
            info['imageLinks']?['thumbnail']?.toString();

        if (coverUrl != null) {
          coverUrl = coverUrl.replaceFirst(
            'http://',
            'https://',
          );
        }

        return Book(
          id: item['id']?.toString() ?? isbn,
          title: info['title']?.toString() ??
              'Judul tidak tersedia',
          author: authors != null && authors.isNotEmpty
              ? authors.join(', ')
              : 'Penulis tidak diketahui',
          year: year,
          coverUrl: coverUrl,
          description: info['description']?.toString(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  // ==========================================
  // 6. MENGAMBIL DETAIL BUKU
  // ==========================================

  Future<Book> getBookDetail(Book book) async {
    Map<String, dynamic>? work;
    String? description;

    if (book.id.startsWith('/works/')) {
      work = await _getJson(
        Uri.parse('https://openlibrary.org${book.id}.json'),
      );

      if (work != null) {
        description =
            Book.fromDetailJson(book, work).description;
      }

      if (_isEmpty(description)) {
        final editions = await _getJson(
          Uri.parse(
            'https://openlibrary.org${book.id}/editions.json',
          ),
        );

        for (final item
            in editions?['entries'] as List? ?? []) {
          description =
              Book.fromDetailJson(
                book,
                item as Map<String, dynamic>,
              ).description;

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

    return Book.fromDetailJson(
      book,
      {'description': description},
    );
  }

  // ==========================================
  // 7. MENGAMBIL DATA JSON
  // ==========================================

  bool _isEmpty(String? text) {
    return text == null || text.trim().isEmpty;
  }

  Future<Map<String, dynamic>?> _getJson(Uri uri) async {
    try {
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      return jsonDecode(response.body)
          as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // ==========================================
  // 8. MENGAMBIL DESKRIPSI GOOGLE BOOKS
  // ==========================================

  Future<String?> _getGoogleDescription(Book book) async {
    final data = await _getJson(
      Uri.https(
        'www.googleapis.com',
        '/books/v1/volumes',
        {
          'q': 'intitle:"${book.title}" '
              'inauthor:"${book.author}"',
          'maxResults': '5',
        },
      ),
    );

    for (final item in data?['items'] as List? ?? []) {
      final info = item['volumeInfo'];
      final title =
          info?['title']?.toString().toLowerCase();

      if (title == book.title.toLowerCase() &&
          info['description'] != null) {
        return info['description'].toString();
      }
    }

    return null;
  }

  // ==========================================
  // 9. RINGKASAN OTOMATIS
  // ==========================================

  String _makeSummary(
    Book book,
    Map<String, dynamic>? work,
  ) {
    final year = book.year != null
        ? ', pertama terbit tahun ${book.year}'
        : '';

    final subjects =
        (work?['subjects'] as List? ?? [])
            .take(5)
            .join(', ');

    final topic =
        subjects.isEmpty ? '' : ' Topik: $subjects.';

    return '${book.title} adalah buku karya '
        '${book.author}$year.$topic';
  }

  // ==========================================
  // 10. URL HALAMAN BUKU
  // ==========================================

  String getBookPageUrl(Book book) {
    if (book.id.startsWith('/works/')) {
      return 'https://openlibrary.org${book.id}';
    }

    return 'https://books.google.com/books?id=${book.id}';
  }
}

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

  String getBookPageUrl(Book book) {
    return 'https://openlibrary.org${book.id}';
  }
}


import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/book.dart';

enum BookAccessStatus {
  readable,
  borrowable,
  unavailable,
  restricted,
  unknown,
}

class BookAvailability {
  final BookAccessStatus status;
  final String? identifier;

  const BookAvailability({
    required this.status,
    this.identifier,
  });

  String? get accessUrl {
    if (identifier == null || identifier!.isEmpty) {
      return null;
    }

    return 'https://archive.org/details/$identifier';
  }

  String get message {
    switch (status) {
      case BookAccessStatus.readable:
        return 'Buku tersedia untuk dibaca secara online.';
      case BookAccessStatus.borrowable:
        return 'Buku tersedia untuk dipinjam.';
      case BookAccessStatus.unavailable:
        return 'Buku sedang dipinjam atau belum tersedia.';
      case BookAccessStatus.restricted:
        return 'Buku memiliki akses terbatas.';
      case BookAccessStatus.unknown:
        return 'Informasi ketersediaan buku belum ditemukan.';
    }
  }
}

class BookAvailabilityService {
  static const String _baseUrl =
      'https://openlibrary.org/search.json';

  Future<BookAvailability> checkAvailability(Book book) async {
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'q': '${book.title} ${book.author}',
        'fields': '*,availability',
        'limit': '10',
      },
    );

    try {
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal mengecek ketersediaan buku. '
          'Kode: ${response.statusCode}',
        );
      }

      final data =
          jsonDecode(response.body) as Map<String, dynamic>;

      final docs = data['docs'] as List? ?? [];

      if (docs.isEmpty) {
        return const BookAvailability(
          status: BookAccessStatus.unknown,
        );
      }

      final normalizedTitle = book.title.trim().toLowerCase();

      final matchingDocs = docs.where((item) {
        final title =
            item['title']?.toString().trim().toLowerCase() ?? '';

        return title == normalizedTitle;
      }).toList();

      final candidates =
          matchingDocs.isNotEmpty ? matchingDocs : docs;

      for (final item in candidates) {
        if (item is! Map) continue;

        final availability = item['availability'];

        if (availability is! Map) continue;

        final status =
            availability['status']?.toString() ?? '';

        final identifier =
            availability['identifier']?.toString();

        switch (status) {
          case 'open':
            return BookAvailability(
              status: BookAccessStatus.readable,
              identifier: identifier,
            );

          case 'borrow_available':
            return BookAvailability(
              status: BookAccessStatus.borrowable,
              identifier: identifier,
            );

          case 'borrow_unavailable':
            return BookAvailability(
              status: BookAccessStatus.unavailable,
              identifier: identifier,
            );

          case 'private':
            return BookAvailability(
              status: BookAccessStatus.restricted,
              identifier: identifier,
            );
        }
      }

      return const BookAvailability(
        status: BookAccessStatus.unknown,
      );
    } on TimeoutException {
      throw Exception(
        'Pengecekan terlalu lama. Periksa koneksi internet.',
      );
    } on FormatException {
      throw Exception('Format data dari server tidak valid.');
    } on http.ClientException {
      throw Exception('Tidak dapat terhubung ke server.');
    }
  }
}

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../services/book_service.dart';
import 'book_detail_page.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.ean13],
  );
  final BookService _bookService = BookService();
  final TextEditingController _isbnController = TextEditingController();

  bool _isSearching = false;
  String? _lastCode;

  @override
  void dispose() {
    _controller.dispose();
    _isbnController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final code = barcode.rawValue;
      // ISBN-13 selalu diawali 978 atau 979
      if (code != null &&
          code != _lastCode &&
          (code.startsWith('978') || code.startsWith('979'))) {
        _searchIsbn(code);
        return;
      }
    }
  }

  Future<void> _searchIsbn(String isbn) async {
    if (_isSearching || isbn.isEmpty) return;

    setState(() {
      _isSearching = true;
      _lastCode = isbn;
    });

    String message = 'Buku dengan ISBN $isbn tidak ditemukan.';

    try {
      final books = await _bookService.searchBooks('isbn:$isbn');
      if (!mounted) return;

      if (books.isNotEmpty) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BookDetailPage(book: books.first),
          ),
        );
        return;
      }
    } catch (_) {
      message = 'Gagal mencari buku. Periksa koneksi internet.';
      _lastCode = null;
    }

    if (!mounted) return;

    setState(() {
      _isSearching = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan ISBN')),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                ),
                if (_isSearching)
                  const Center(child: CircularProgressIndicator()),
              ],
            ),
          ),
          // Cadangan kalau kamera sulit membaca barcode
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _isbnController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Atau ketik nomor ISBN',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Cari',
                  icon: const Icon(Icons.search),
                  onPressed: () => _searchIsbn(
                    _isbnController.text.replaceAll(RegExp(r'[^0-9Xx]'), ''),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
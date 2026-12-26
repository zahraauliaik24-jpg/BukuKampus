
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
  // ==========================================
  // CONTROLLER SCANNER
  // ==========================================

  final MobileScannerController _controller =
      MobileScannerController(
    facing: CameraFacing.back,
    formats: const [
      BarcodeFormat.ean13,
    ],
    detectionSpeed: DetectionSpeed.normal,
    detectionTimeoutMs: 150,
    autoZoom: true,
  );

  final BookService _bookService = BookService();
  final TextEditingController _isbnController =
      TextEditingController();

  bool _isSearching = false;
  String? _lastCode;

  @override
  void dispose() {
    _controller.dispose();
    _isbnController.dispose();
    super.dispose();
  }

  // ==========================================
  // MEMBACA BARCODE
  // ==========================================

  void _onDetect(BarcodeCapture capture) {
    if (_isSearching) return;

    for (final barcode in capture.barcodes) {
      final code = barcode.rawValue;

      if (code == null || code == _lastCode) continue;

      // ISBN-13 diawali 978 atau 979
      if (code.startsWith('978') ||
          code.startsWith('979')) {
        _isbnController.text = code;
        _searchIsbn(code);
        return;
      }
    }
  }

  // ==========================================
  // MENCARI BUKU BERDASARKAN ISBN
  // ==========================================

  Future<void> _searchIsbn(String isbn) async {
    final cleanIsbn =
        isbn.replaceAll(RegExp(r'[^0-9Xx]'), '');

    if (_isSearching || cleanIsbn.isEmpty) return;

    setState(() {
      _isSearching = true;
      _lastCode = cleanIsbn;
    });

    try {
      // Pencarian Open Library dan Google Books
      final books =
          await _bookService.searchBookByIsbn(cleanIsbn);

      if (!mounted) return;

      if (books.isNotEmpty) {
        // Hentikan kamera sebelum membuka detail
        await _controller.stop();

        if (!mounted) return;

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookDetailPage(
              book: books.first,
            ),
          ),
        );

        if (!mounted) return;

        setState(() {
          _isSearching = false;
          _lastCode = null;
        });

        await _controller.start();
        return;
      }

      if (!mounted) return;

      setState(() {
        _isSearching = false;
        _lastCode = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Buku tidak ditemukan di Open Library maupun Google Books.',
          ),
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSearching = false;
        _lastCode = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // ==========================================
  // TAMPILAN HALAMAN SCANNER
  // ==========================================

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF173B70);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan ISBN'),
        actions: [
          IconButton(
            tooltip: 'Nyalakan atau matikan flash',
            icon: const Icon(Icons.flash_on),
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            tooltip: 'Ganti kamera',
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),

      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Kamera scanner
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                ),

                // Petunjuk scan
                Positioned(
                  top: 25,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Arahkan kamera ke barcode ISBN '
                      'pada bagian belakang buku.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),

                // Garis panduan barcode
                Center(
                  child: Container(
                    width: 280,
                    height: 130,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                // Loading pencarian
                if (_isSearching)
                  Container(
                    color: Colors.black54,
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            color: Colors.white,
                          ),
                          SizedBox(height: 15),
                          Text(
                            'Sedang mencari buku...',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ==================================
          // INPUT ISBN MANUAL
          // ==================================

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tidak bisa memindai barcode?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: _isbnController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Masukkan nomor ISBN',
                    prefixIcon: const Icon(
                      Icons.menu_book,
                      color: navy,
                    ),
                    suffixIcon: IconButton(
                      tooltip: 'Cari buku',
                      icon: const Icon(
                        Icons.search,
                        color: navy,
                      ),
                      onPressed: _isSearching
                          ? null
                          : () => _searchIsbn(
                                _isbnController.text,
                              ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onSubmitted: _searchIsbn,
                ),

                const SizedBox(height: 8),

                const Text(
                  'Gunakan ISBN-10 atau ISBN-13 '
                  'yang tertera pada buku.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

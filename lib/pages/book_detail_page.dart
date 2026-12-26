
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/book.dart';
import '../state/reading_list_state.dart';
import '../services/book_availability_service.dart';
import '../services/book_service.dart';
import '../utils/app_colors.dart';
import 'book_notes_page.dart';

class BookDetailPage extends StatefulWidget {
  final Book book;

  const BookDetailPage({
    super.key,
    required this.book,
  });

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  final BookAvailabilityService _availabilityService =
      BookAvailabilityService();

  final BookService _bookService = BookService();

  late Book _book;
  bool _isLoadingDetail = false;

  BookAvailability? _availability;
  bool _isChecking = true;
  bool _isOpening = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _book = widget.book;
    _loadDetail();
    _checkAvailability();
  }

  Future<void> _loadDetail() async {
    if (_book.description?.isNotEmpty == true) return;

    setState(() => _isLoadingDetail = true);

    try {
      final detail = await _bookService.getBookDetail(_book);
      if (!mounted) return;
      setState(() => _book = detail);
    } catch (e) {
      debugPrint('Gagal memuat deskripsi: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingDetail = false);
      }
    }
  }

  Future<void> _checkAvailability() async {
    setState(() {
      _isChecking = true;
      _errorMessage = null;
    });

    try {
      final result = await _availabilityService
          .checkAvailability(widget.book);

      if (!mounted) return;

      setState(() {
        _availability = result;
        _isChecking = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isChecking = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _saveBook() async {
    try {
      final readingState = context.read<ReadingListState>();

      if (readingState.isBookSaved(widget.book.id)) {
        _showMessage('Buku sudah ada di daftar bacaan.');
        return;
      }

      await readingState.addBook(_book);

      if (!mounted) return;

      _showMessage(
        'Buku berhasil ditambahkan ke daftar bacaan.',
        color: AppColors.success,
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Gagal menyimpan buku: $e',
        color: AppColors.error,
      );
    }
  }

  Future<void> _openBook() async {
    final url = _availability?.accessUrl;

    if (url == null) {
      _showMessage('Link buku belum tersedia.');
      return;
    }

    setState(() => _isOpening = true);

    try {
      final uri = Uri.parse(url);

      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        _showMessage('Tidak dapat membuka halaman buku.');
      }
    } catch (e) {
      if (mounted) {
        _showMessage('Gagal membuka buku: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isOpening = false);
      }
    }
  }

  void _showMessage(
    String message, {
    Color? color,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 170,
      height: 245,
      color: AppColors.border,
      child: const Icon(
        Icons.menu_book,
        size: 65,
        color: AppColors.primary,
      ),
    );
  }

  Widget _availabilityCard() {
    if (_isChecking) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Text('Mengecek ketersediaan buku...'),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gagal mengecek ketersediaan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              _errorMessage!,
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            TextButton.icon(
              onPressed: _checkAvailability,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final availability = _availability!;

    final isReadable =
        availability.status == BookAccessStatus.readable;

    final isBorrowable =
        availability.status == BookAccessStatus.borrowable;

    final isUnavailable =
        availability.status == BookAccessStatus.unavailable;

    final isRestricted =
        availability.status == BookAccessStatus.restricted;

    final Color statusColor = isReadable || isBorrowable
        ? AppColors.success
        : AppColors.error;

    final IconData statusIcon = isReadable
        ? Icons.menu_book
        : isBorrowable
            ? Icons.bookmark_added_outlined
            : Icons.info_outline;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, color: statusColor),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Ketersediaan Buku',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: _checkAvailability,
                icon: const Icon(Icons.refresh),
                tooltip: 'Periksa kembali',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            availability.message,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          if (isReadable || isBorrowable)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isOpening ? null : _openBook,
                icon: Icon(
                  isReadable
                      ? Icons.menu_book
                      : Icons.bookmark_add_outlined,
                ),
                label: Text(
                  _isOpening
                      ? 'Membuka...'
                      : isReadable
                          ? 'Baca Sekarang'
                          : 'Pinjam Buku',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            )
          else if (isUnavailable || isRestricted)
            const Text(
              'Silakan periksa kembali nanti atau cari edisi lain.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            )
          else
            const Text(
              'Coba cari judul atau edisi buku lainnya.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Detail Buku',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: book.coverUrl != null
                    ? Image.network(
                        book.coverUrl!,
                        width: 170,
                        height: 245,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _placeholder();
                        },
                      )
                    : _placeholder(),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                book.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                book.author,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                book.year?.toString() ??
                    'Tahun terbit tidak diketahui',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Tentang Buku',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _isLoadingDetail
                  ? 'Memuat deskripsi...'
                  : book.description?.isNotEmpty == true
                      ? book.description!
                      : 'Deskripsi buku belum tersedia.',
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),

            _availabilityCard(),

            const SizedBox(height: 20),

            // Tombol simpan ke daftar bacaan
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _saveBook,
                icon: const Icon(Icons.bookmark_add_outlined),
                label: const Text('Simpan ke Daftar Bacaan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Tombol catatan pribadi
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookNotesPage(book: _book),
                    ),
                  );
                },
                icon: const Icon(Icons.note_alt_outlined),
                label: const Text('Catatan Pribadi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(
                    color: AppColors.primary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

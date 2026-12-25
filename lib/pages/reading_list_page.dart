
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/reading_list_item.dart';
import '../state/reading_list_state.dart';
import '../utils/app_colors.dart';
import 'book_detail_page.dart';

class ReadingListPage extends StatelessWidget {
  const ReadingListPage({super.key});

  void _openBookDetail(BuildContext context, ReadingListItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailPage(book: item.book),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReadingListState>(
      builder: (context, readingState, child) {
        if (readingState.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (readingState.items.isEmpty) {
          return _buildEmptyState();
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            _buildSummary(readingState),
            const SizedBox(height: 26),

            _buildSection(
              context,
              'Ingin Dibaca',
              readingState.wantToRead,
              Icons.bookmark_outline,
              const Color(0xFF547DB5),
            ),

            _buildSection(
              context,
              'Sedang Dibaca',
              readingState.currentlyReading,
              Icons.menu_book_rounded,
              const Color(0xFFE49A36),
            ),

            _buildSection(
              context,
              'Selesai Dibaca',
              readingState.finished,
              Icons.check_circle_outline,
              const Color(0xFF32966B),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                size: 65,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Daftar Bacaan Masih Kosong',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Temukan buku menarik dan simpan ke daftar bacaanmu.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(ReadingListState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            Color(0xFF527DB8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.library_books_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Buku Tersimpan',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${state.items.length} Buku',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white30),
          const SizedBox(height: 10),
          Row(
            children: [
              _summaryItem('Ingin Dibaca', state.wantToRead.length),
              _summaryItem(
                'Sedang Dibaca',
                state.currentlyReading.length,
              ),
              _summaryItem('Selesai', state.finished.length),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String title, int count) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<ReadingListItem> items,
    IconData icon,
    Color color,
  ) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: Row(
            children: [
              Icon(icon, color: color, size: 21),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${items.length}',
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...items.map(
          (item) => _buildBookCard(context, item),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget _buildBookCard(
    BuildContext context,
    ReadingListItem item,
  ) {
    return Card(
      color: Theme.of(context).cardColor,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Sampul buku bisa ditekan untuk membuka detail.
            InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: () => _openBookDetail(context, item),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: item.book.coverUrl != null
                    ? Image.network(
                        item.book.coverUrl!,
                        width: 68,
                        height: 94,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _placeholder(),
                      )
                    : _placeholder(),
              ),
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul dan penulis juga bisa ditekan.
                  InkWell(
                    onTap: () => _openBookDetail(context, item),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.book.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Dropdown status tetap berfungsi.
                  _buildStatusDropdown(context, item),
                ],
              ),
            ),

            IconButton(
              tooltip: 'Hapus buku',
              visualDensity: VisualDensity.compact,
              onPressed: () => _confirmDelete(context, item),
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDropdown(
    BuildContext context,
    ReadingListItem item,
  ) {
    final color = _statusColor(item.status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(9),
      ),
      child: DropdownButton<ReadingStatus>(
        value: item.status,
        isDense: true,
        underline: const SizedBox(),
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: color,
          size: 19,
        ),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        borderRadius: BorderRadius.circular(12),
        items: ReadingStatus.values.map((status) {
          return DropdownMenuItem<ReadingStatus>(
            value: status,
            child: Text(_statusLabel(status)),
          );
        }).toList(),
        onChanged: (newStatus) {
          if (newStatus != null) {
            context.read<ReadingListState>().updateStatus(
                  item.book.id,
                  newStatus,
                );
          }
        },
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 68,
      height: 94,
      color: AppColors.background,
      child: const Icon(
        Icons.menu_book_rounded,
        color: AppColors.primary,
        size: 30,
      ),
    );
  }

  Color _statusColor(ReadingStatus status) {
    switch (status) {
      case ReadingStatus.wantToRead:
        return const Color(0xFF547DB5);
      case ReadingStatus.currentlyReading:
        return const Color(0xFFE49A36);
      case ReadingStatus.finished:
        return const Color(0xFF32966B);
    }
  }

  String _statusLabel(ReadingStatus status) {
    switch (status) {
      case ReadingStatus.wantToRead:
        return 'Ingin Dibaca';
      case ReadingStatus.currentlyReading:
        return 'Sedang Dibaca';
      case ReadingStatus.finished:
        return 'Selesai Dibaca';
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ReadingListItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Buku?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus "${item.book.title}" dari daftar bacaan?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Hapus',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await context.read<ReadingListState>().removeBook(item.book.id);
    }
  }
}

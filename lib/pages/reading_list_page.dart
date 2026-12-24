
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/reading_list_item.dart';
import '../state/reading_list_state.dart';
import '../utils/app_colors.dart';

class ReadingListPage extends StatelessWidget {
  const ReadingListPage({super.key});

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
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 75,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Daftar Bacaan Masih Kosong',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Cari dan simpan buku yang ingin kamu baca.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSummary(readingState),
            const SizedBox(height: 20),

            _buildSection(
              context,
              'Ingin Dibaca',
              readingState.wantToRead,
            ),
            _buildSection(
              context,
              'Sedang Dibaca',
              readingState.currentlyReading,
            ),
            _buildSection(
              context,
              'Selesai Dibaca',
              readingState.finished,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummary(ReadingListState state) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.library_books,
            color: Colors.white,
            size: 38,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Buku Tersimpan',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${state.items.length} Buku',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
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
  ) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            '$title (${items.length})',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...items.map(
          (item) => _buildBookCard(context, item),
        ),
        const SizedBox(height: 16),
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
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(
          color: AppColors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: item.book.coverUrl != null
                  ? Image.network(
                      item.book.coverUrl!,
                      width: 65,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _placeholder(),
                    )
                  : _placeholder(),
            ),
            const SizedBox(width: 12),
            Expanded(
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
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButton<ReadingStatus>(
                    value: item.status,
                    isExpanded: true,
                    isDense: true,
                    underline: const SizedBox(),
                    items: ReadingStatus.values.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(
                          _statusLabel(status),
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: (newStatus) {
                      if (newStatus != null) {
                        context
                            .read<ReadingListState>()
                            .updateStatus(
                              item.book.id,
                              newStatus,
                            );
                      }
                    },
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Hapus buku',
              onPressed: () {
                _confirmDelete(context, item);
              },
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 65,
      height: 90,
      color: AppColors.background,
      child: const Icon(
        Icons.menu_book,
        color: AppColors.primary,
        size: 30,
      ),
    );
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
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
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
      await context
          .read<ReadingListState>()
          .removeBook(item.book.id);
    }
  }
}

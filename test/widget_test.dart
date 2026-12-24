import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

import 'package:buku_kampus/main.dart';
import 'package:buku_kampus/state/theme_state.dart';
import 'package:buku_kampus/state/reading_list_state.dart';

void main() {
  testWidgets(
    'BukuKampus menampilkan halaman utama',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => ReadingListState(),
            ),
            ChangeNotifierProvider(
              create: (_) => ThemeState(),
            ),
          ],
          child: const BukuKampusApp(),
        ),
      );

      expect(
        find.text('Selamat Datang di BukuKampus'),
        findsOneWidget,
      );
    },
  );
}
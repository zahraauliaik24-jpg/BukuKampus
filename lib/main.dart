import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/reading_list_state.dart';
import 'state/theme_state.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ReadingListState(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeState()..loadTheme(),
        ),
      ],
      child: const BukuKampusApp(),
    ),
  );
}

class BukuKampusApp extends StatelessWidget {
  const BukuKampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeState>(
      builder: (context, themeState, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'BukuKampus',
          theme: themeState.lightTheme,
          darkTheme: themeState.darkTheme,
          themeMode: themeState.themeMode,
          home: const Scaffold(
            body: Center(
              child: Text(
                'Selamat Datang di BukuKampus',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
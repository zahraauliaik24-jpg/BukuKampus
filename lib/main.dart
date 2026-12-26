
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'firebase_options.dart';
import 'auth_gate.dart';
import 'state/reading_list_state.dart';
import 'state/theme_state.dart';
import 'state/book_note_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ReadingListState()..loadReadingList(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeState()..loadTheme(),
        ),
        ChangeNotifierProvider(
          create: (_) => BookNoteState()..loadNotes(),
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
          home: const AuthGate(),
        );
      },
    );
  }
}

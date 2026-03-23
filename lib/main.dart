import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/local_db/database_service.dart';
import 'data/repositories/note_repository.dart';
import 'providers/node_provider.dart';
import 'providers/canvas_provider.dart';
import 'providers/theme_provider.dart';
import 'utils/app_theme.dart';
import 'screens/home_screen.dart';
import 'providers/onboarding_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Data Layer
  final databaseService = DatabaseService();
  await databaseService.init();
  final noteRepository = NoteRepository(databaseService);

  final nodeProvider = NodeProvider(noteRepository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CanvasProvider()),
        ChangeNotifierProvider(create: (_) => OnboardingProvider()),
        ChangeNotifierProvider.value(value: nodeProvider),
      ],
      child: const ProVerseApp(),
    ),
  );
}

class ProVerseApp extends StatelessWidget {
  const ProVerseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'ProVerse',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const HomeScreen(),
        );
      },
    );
  }
}

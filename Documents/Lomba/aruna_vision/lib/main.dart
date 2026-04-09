import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'history_screen.dart';
import 'learning_screen.dart';
import 'routes.dart';
import 'scan_screen.dart';

void main() {
  runApp(const ArunaVisionApp());
}

class ArunaVisionApp extends StatelessWidget {
  const ArunaVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aruna Vision',
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.cyan,
        scaffoldBackgroundColor: Colors.cyan[50],
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.cyan)
            .copyWith(secondary: Colors.amber),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          bodyMedium: TextStyle(fontSize: 16),
        ),
      ),
      initialRoute: ArunaVisionRoutes.home,
      onGenerateRoute: (RouteSettings settings) {
        switch (settings.name) {
          case ArunaVisionRoutes.home:
            return MaterialPageRoute(
              builder: (_) => const HomeScreen(),
            );
          case ArunaVisionRoutes.scan:
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
              builder: (_) => ScanScreen(
                studentName: args?['studentName'] as String? ?? '',
              ),
            );
          case ArunaVisionRoutes.learning:
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
              builder: (_) => LearningScreen(
                studentName: args?['studentName'] as String? ?? 'Student',
                topic: args?['topic'] as String? ?? 'Flashcards',
              ),
            );
          case ArunaVisionRoutes.history:
            return MaterialPageRoute(
              builder: (_) => const HistoryScreen(),
            );
          default:
            return MaterialPageRoute(
              builder: (_) => const HomeScreen(),
            );
        }
      },
    );
  }
}


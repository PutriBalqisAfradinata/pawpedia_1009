import 'package:flutter/material.dart';

import 'models/breed.dart';
import 'pages/breed_detail_page.dart';
import 'pages/login_page.dart';
import 'pages/main_shell_page.dart';
import 'pages/register_page.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const PawPediaApp());
}

class PawPediaApp extends StatefulWidget {
  const PawPediaApp({super.key});

  @override
  State<PawPediaApp> createState() => _PawPediaAppState();
}

class _PawPediaAppState extends State<PawPediaApp> {
  bool _isDarkMode = false;

  void _toggleDarkMode(bool value) {
    setState(() {
      _isDarkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawPedia 1009',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/main': (_) => MainShellPage(
          isDarkMode: _isDarkMode,
          onToggleDarkMode: _toggleDarkMode,
        ),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/detail' && settings.arguments is Breed) {
          final breed = settings.arguments! as Breed;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => BreedDetailPage(breed: breed),
          );
        }
        return null;
      },
    );
  }
}

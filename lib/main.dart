import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/breed.dart';
import 'pages/breed_detail_page.dart';
import 'pages/login_page.dart';
import 'pages/main_shell_page.dart';
import 'pages/register_page.dart';
import 'providers/breed_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/settings_provider.dart';
import 'services/db_helper.dart';
import 'services/dog_api_service.dart';
import 'services/prefs_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PawPediaApp());
}

class PawPediaApp extends StatelessWidget {
  const PawPediaApp({
    super.key,
    this.apiService,
    this.prefsService,
    this.dbHelper,
  });

  final DogApiService? apiService;
  final PrefsService? prefsService;
  final DatabaseHelper? dbHelper;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(prefsService: prefsService),
        ),
        ChangeNotifierProvider(
          create: (_) => BreedProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoriteProvider(dbHelper: dbHelper),
        ),
      ],
      child: const _PawPediaMaterialApp(),
    );
  }
}

class _PawPediaMaterialApp extends StatelessWidget {
  const _PawPediaMaterialApp();

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.watch<SettingsProvider>().isDarkMode;

    return MaterialApp(
      title: 'PawPedia 1009',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/main': (_) => const MainShellPage(),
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

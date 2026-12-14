import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'models/breed.dart';
import 'pages/breed_detail_page.dart';
import 'pages/login_page.dart';
import 'pages/main_shell_page.dart';
import 'pages/register_page.dart';
import 'providers/breed_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/settings_provider.dart';
import 'services/auth_service.dart';
import 'services/db_helper.dart';
import 'services/dog_api_service.dart';
import 'services/prefs_service.dart';
import 'theme/app_theme.dart';
import 'widgets/state_views.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const PawPediaApp());
}

class PawPediaApp extends StatelessWidget {
  const PawPediaApp({
    super.key,
    this.authService,
    this.apiService,
    this.prefsService,
    this.dbHelper,
  });

  final AuthService? authService;
  final DogApiService? apiService;
  final PrefsService? prefsService;
  final DatabaseHelper? dbHelper;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => authService ?? AuthService(),
        ),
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
      home: const AuthGate(),
      routes: {
        '/register': (_) => const RegisterPage(),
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

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _syncedUserId;

  void _syncFavoriteUser(String? uid) {
    if (_syncedUserId == uid) return;
    _syncedUserId = uid;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FavoriteProvider>().setUserId(uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();

    return StreamBuilder<AuthUser?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData &&
            authService.currentUser == null) {
          return const Scaffold(
            body: LoadingStateView(message: 'Memeriksa sesi akun...'),
          );
        }

        final user = snapshot.data;
        _syncFavoriteUser(user?.uid);

        if (user != null) {
          return const MainShellPage();
        }
        return const LoginPage();
      },
    );
  }
}

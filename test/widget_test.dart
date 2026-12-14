import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pawpedia_1009/main.dart';
import 'package:pawpedia_1009/models/breed.dart';
import 'package:pawpedia_1009/models/dog_fact.dart';
import 'package:pawpedia_1009/models/dog_group.dart';
import 'package:pawpedia_1009/models/favorite_breed.dart';
import 'package:pawpedia_1009/services/auth_service.dart';
import 'package:pawpedia_1009/services/db_helper.dart';
import 'package:pawpedia_1009/services/dog_api_service.dart';

class FakeAuthService extends AuthService {
  FakeAuthService({this.shouldFailLogin = false});

  bool shouldFailLogin;
  AuthUser? _user;
  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> get authStateChanges async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (shouldFailLogin) {
      throw AuthException(
        AuthService.mapFirebaseErrorCode('invalid-credential'),
        code: 'invalid-credential',
      );
    }
    final loggedIn = AuthUser(uid: 'uid-1009', email: email.trim());
    _user = loggedIn;
    _controller.add(loggedIn);
    return loggedIn;
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    final created = AuthUser(uid: 'uid-new', email: email.trim());
    _user = created;
    _controller.add(created);
    return created;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}

class FakeDogApiService extends DogApiService {
  FakeDogApiService({
    this.shouldFail = false,
    this.breedsToReturn = sampleBreeds,
  });

  bool shouldFail;
  final List<Breed> breedsToReturn;

  @override
  Future<List<DogGroup>> fetchGroups() async {
    if (shouldFail) {
      throw const DogApiException('Tidak ada koneksi internet.');
    }
    return const [
      DogGroup(id: 'grp-toy', name: 'Toy Group'),
      DogGroup(id: 'grp-sporting', name: 'Sporting Group'),
    ];
  }

  @override
  Future<BreedsPageResult> fetchBreeds({
    int page = 1,
    int pageSize = 30,
    Map<String, String> groupNamesById = const {},
  }) async {
    if (shouldFail) {
      throw const DogApiException('Tidak ada koneksi internet.');
    }
    return BreedsPageResult(
      breeds: breedsToReturn,
      currentPage: 1,
      nextPage: null,
      totalRecords: breedsToReturn.length,
    );
  }

  @override
  Future<DogFact?> fetchRandomFact() async {
    if (shouldFail) return null;
    return const DogFact(
      id: 'fact-1',
      body: 'Hidung setiap anjing memiliki pola unik seperti sidik jari.',
    );
  }
}

class FakeDatabaseHelper extends DatabaseHelper {
  final Map<String, Map<String, FavoriteBreed>> _rowsByUser = {};

  Map<String, FavoriteBreed> _bucket(String userId) =>
      _rowsByUser.putIfAbsent(userId, () => {});

  @override
  Future<List<FavoriteBreed>> getAllFavorites({String userId = ''}) async =>
      _bucket(userId).values.toList();

  @override
  Future<void> insertFavorite(
    Breed breed, {
    String userId = '',
    String note = '',
    DateTime? savedAt,
  }) async {
    _bucket(userId)[breed.id] = FavoriteBreed(
      breed: breed,
      note: note,
      savedAt: savedAt ?? DateTime.now(),
    );
  }

  @override
  Future<void> updateFavoriteNote(
    String breedId,
    String note, {
    String userId = '',
  }) async {
    final existing = _bucket(userId)[breedId];
    if (existing == null) return;
    _bucket(userId)[breedId] = FavoriteBreed(
      breed: existing.breed,
      note: note,
      savedAt: existing.savedAt,
    );
  }

  @override
  Future<void> deleteFavorite(String breedId, {String userId = ''}) async {
    _bucket(userId).remove(breedId);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Halaman login tampil, validasi form bekerja, dan menampilkan error Bahasa Indonesia',
    (WidgetTester tester) async {
      final fakeAuth = FakeAuthService(shouldFailLogin: true);
      final fakeApi = FakeDogApiService();
      final fakeDb = FakeDatabaseHelper();
      addTearDown(fakeAuth.dispose);

      await tester.pumpWidget(
        PawPediaApp(
          authService: fakeAuth,
          apiService: fakeApi,
          dbHelper: fakeDb,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PawPedia 1009'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);

      await tester.tap(find.text('Masuk'));
      await tester.pump();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);

      // Uji pesan error autentikasi Bahasa Indonesia
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'balqis@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'salah123');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(
        find.text('Email atau kata sandi salah. Silakan periksa kembali.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Alur authStateChanges: login -> daftar ras -> detail -> favorit -> logout',
    (WidgetTester tester) async {
      final fakeAuth = FakeAuthService();
      final fakeApi = FakeDogApiService();
      final fakeDb = FakeDatabaseHelper();
      addTearDown(fakeAuth.dispose);

      await tester.pumpWidget(
        PawPediaApp(
          authService: fakeAuth,
          apiService: fakeApi,
          dbHelper: fakeDb,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'balqis@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), '123456');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Affenpinscher'), findsOneWidget);

      await tester.tap(find.text('Affenpinscher'));
      await tester.pumpAndSettle();

      expect(find.text('Tentang Ras'), findsOneWidget);
      expect(find.text('Germany'), findsOneWidget);

      // Simpan ras ke favorit
      await tester.tap(find.byTooltip('Simpan ke favorit'));
      await tester.pumpAndSettle();

      final saved = await fakeDb.getAllFavorites(userId: 'uid-1009');
      expect(saved.length, 1);
      expect(saved.first.breed.name, 'Affenpinscher');

      // Kembali lalu buka Pengaturan & Logout
      await tester.pageBack();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();

      expect(find.text('balqis@example.com'), findsOneWidget);

      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
      await tester.pumpAndSettle();

      // AuthGate otomatis mengembalikan ke halaman Login
      expect(
        find.text('Masuk untuk menjelajahi ensiklopedia ras anjing'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'State error tampil saat gagal muat API dan tombol Coba Lagi bekerja',
    (WidgetTester tester) async {
      final fakeAuth = FakeAuthService();
      final fakeApi = FakeDogApiService(shouldFail: true);
      final fakeDb = FakeDatabaseHelper();
      addTearDown(fakeAuth.dispose);

      await tester.pumpWidget(
        PawPediaApp(
          authService: fakeAuth,
          apiService: fakeApi,
          dbHelper: fakeDb,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'balqis@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), '123456');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Gagal Memuat Data'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      fakeApi.shouldFail = false;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Affenpinscher'), findsOneWidget);
    },
  );

  testWidgets(
    'Long press menampilkan preview cepat dan swipe-to-delete menghapus favorit',
    (WidgetTester tester) async {
      final fakeAuth = FakeAuthService();
      final fakeApi = FakeDogApiService();
      final fakeDb = FakeDatabaseHelper();
      addTearDown(fakeAuth.dispose);

      await tester.pumpWidget(
        PawPediaApp(
          authService: fakeAuth,
          apiService: fakeApi,
          dbHelper: fakeDb,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'balqis@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), '123456');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Affenpinscher'));
      await tester.pumpAndSettle();
      expect(find.text('Lihat Detail Lengkap'), findsOneWidget);

      Navigator.of(tester.element(find.text('Lihat Detail Lengkap'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Simpan ke favorit').first);
      await tester.pumpAndSettle();
      expect((await fakeDb.getAllFavorites(userId: 'uid-1009')).length, 1);

      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Affenpinscher').last);
      await tester.pumpAndSettle();
      expect(find.text('Tentang Ras'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.drag(
        find.byKey(
          const ValueKey<String>(
            'fav-036feed0-da8a-42c9-ab9a-57449b530b13',
          ),
        ),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();

      expect((await fakeDb.getAllFavorites(userId: 'uid-1009')), isEmpty);
      expect(find.text('Belum Ada Ras Favorit'), findsOneWidget);
    },
  );

  testWidgets(
    'Pencarian memakai debounce 350ms dan layout responsif bekerja di layar lebar',
    (WidgetTester tester) async {
      // Simulasikan layar tablet / landscape lebar (1024 x 768)
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeAuth = FakeAuthService();
      final fakeApi = FakeDogApiService();
      final fakeDb = FakeDatabaseHelper();
      addTearDown(fakeAuth.dispose);

      await tester.pumpWidget(
        PawPediaApp(
          authService: fakeAuth,
          apiService: fakeApi,
          dbHelper: fakeDb,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'balqis@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), '123456');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      // Ketik kata kunci: sebelum 350ms, Golden Retriever masih tampil (debounce aktif)
      await tester.enterText(find.byType(TextField), 'Poodle');
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Golden Retriever'), findsOneWidget);

      // Setelah melewati 350ms debounce, filter aktif dan hanya Poodle yang tampil
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(Card, 'Poodle'), findsOneWidget);
      expect(find.widgetWithText(Card, 'Golden Retriever'), findsNothing);

      // Buka detail di layar lebar (split 2 kolom LayoutBuilder)
      await tester.tap(find.widgetWithText(Card, 'Poodle'));
      await tester.pumpAndSettle();
      expect(find.byType(VerticalDivider), findsOneWidget);
      expect(find.text('Tentang Ras'), findsOneWidget);
    },
  );
}

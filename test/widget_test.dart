import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pawpedia_1009/main.dart';
import 'package:pawpedia_1009/models/breed.dart';
import 'package:pawpedia_1009/models/dog_fact.dart';
import 'package:pawpedia_1009/models/dog_group.dart';
import 'package:pawpedia_1009/models/favorite_breed.dart';
import 'package:pawpedia_1009/services/db_helper.dart';
import 'package:pawpedia_1009/services/dog_api_service.dart';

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
  final Map<String, FavoriteBreed> _rows = {};

  @override
  Future<List<FavoriteBreed>> getAllFavorites() async =>
      _rows.values.toList();

  @override
  Future<void> insertFavorite(
    Breed breed, {
    String note = '',
    DateTime? savedAt,
  }) async {
    _rows[breed.id] = FavoriteBreed(
      breed: breed,
      note: note,
      savedAt: savedAt ?? DateTime.now(),
    );
  }

  @override
  Future<void> updateFavoriteNote(String breedId, String note) async {
    final existing = _rows[breedId];
    if (existing == null) return;
    _rows[breedId] = FavoriteBreed(
      breed: existing.breed,
      note: note,
      savedAt: existing.savedAt,
    );
  }

  @override
  Future<void> deleteFavorite(String breedId) async {
    _rows.remove(breedId);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Halaman login PawPedia 1009 tampil dan bisa validasi form', (
    WidgetTester tester,
  ) async {
    final fakeApi = FakeDogApiService();
    final fakeDb = FakeDatabaseHelper();
    await tester.pumpWidget(
      PawPediaApp(apiService: fakeApi, dbHelper: fakeDb),
    );

    expect(find.text('PawPedia 1009'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
  });

  testWidgets(
    'Navigasi dari login ke daftar ras, simpan favorit, dan detail berhasil',
    (WidgetTester tester) async {
      final fakeApi = FakeDogApiService();
      final fakeDb = FakeDatabaseHelper();
      await tester.pumpWidget(
        PawPediaApp(apiService: fakeApi, dbHelper: fakeDb),
      );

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

      // Simpan ras ke favorit dan pastikan muncul di tab Favorit
      await tester.tap(find.byTooltip('Simpan ke favorit'));
      await tester.pumpAndSettle();

      final saved = await fakeDb.getAllFavorites();
      expect(saved.length, 1);
      expect(saved.first.breed.name, 'Affenpinscher');
    },
  );

  testWidgets(
    'State error tampil saat gagal muat API dan tombol Coba Lagi bekerja',
    (WidgetTester tester) async {
      final fakeApi = FakeDogApiService(shouldFail: true);
      final fakeDb = FakeDatabaseHelper();
      await tester.pumpWidget(
        PawPediaApp(apiService: fakeApi, dbHelper: fakeDb),
      );

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'balqis@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), '123456');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Gagal Memuat Data'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      // Pulihkan fake API lalu tekan Coba Lagi
      fakeApi.shouldFail = false;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Affenpinscher'), findsOneWidget);
    },
  );

  testWidgets(
    'Long press menampilkan preview cepat dan swipe-to-delete menghapus favorit',
    (WidgetTester tester) async {
      final fakeApi = FakeDogApiService();
      final fakeDb = FakeDatabaseHelper();
      await tester.pumpWidget(
        PawPediaApp(apiService: fakeApi, dbHelper: fakeDb),
      );

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'balqis@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), '123456');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      // Long press pada kartu ras membuka bottom sheet preview
      await tester.longPress(find.text('Affenpinscher'));
      await tester.pumpAndSettle();
      expect(find.text('Lihat Detail Lengkap'), findsOneWidget);

      // Tutup bottom sheet lalu simpan Affenpinscher ke favorit
      Navigator.of(tester.element(find.text('Lihat Detail Lengkap'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Simpan ke favorit').first);
      await tester.pumpAndSettle();
      expect((await fakeDb.getAllFavorites()).length, 1);

      // Pindah ke tab Favorit, cek Hero ke Detail tidak bentrok tag
      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Affenpinscher').last);
      await tester.pumpAndSettle();
      expect(find.text('Tentang Ras'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      // Swipe-to-delete (geser ke kiri) menghapus item dari favorit
      await tester.drag(
        find.byKey(
          const ValueKey<String>(
            'fav-036feed0-da8a-42c9-ab9a-57449b530b13',
          ),
        ),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();

      expect((await fakeDb.getAllFavorites()), isEmpty);
      expect(find.text('Belum Ada Ras Favorit'), findsOneWidget);
    },
  );
}

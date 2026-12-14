import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pawpedia_1009/models/breed.dart';
import 'package:pawpedia_1009/models/dog_fact.dart';
import 'package:pawpedia_1009/models/dog_group.dart';
import 'package:pawpedia_1009/models/favorite_breed.dart';
import 'package:pawpedia_1009/providers/breed_provider.dart';
import 'package:pawpedia_1009/providers/favorite_provider.dart';
import 'package:pawpedia_1009/providers/settings_provider.dart';
import 'package:pawpedia_1009/services/auth_service.dart';
import 'package:pawpedia_1009/services/db_helper.dart';
import 'package:pawpedia_1009/services/dog_api_service.dart';

class _StubDogApiService extends DogApiService {
  _StubDogApiService({
    this.breeds = sampleBreeds,
    this.secondPageBreeds = const [],
    this.throwError = false,
  });

  final List<Breed> breeds;
  final List<Breed> secondPageBreeds;
  final bool throwError;

  @override
  Future<List<DogGroup>> fetchGroups() async => const [];

  @override
  Future<DogFact?> fetchRandomFact() async => null;

  @override
  Future<BreedsPageResult> fetchBreeds({
    int page = 1,
    int pageSize = 30,
    Map<String, String> groupNamesById = const {},
  }) async {
    if (throwError) {
      throw const DogApiException('Koneksi gagal');
    }
    if (page == 2) {
      return BreedsPageResult(
        breeds: secondPageBreeds,
        currentPage: 2,
        nextPage: null,
        totalRecords: breeds.length + secondPageBreeds.length,
      );
    }
    return BreedsPageResult(
      breeds: breeds,
      currentPage: 1,
      nextPage: secondPageBreeds.isNotEmpty ? 2 : null,
      totalRecords: breeds.length + secondPageBreeds.length,
    );
  }
}

class FakeDatabaseHelper extends DatabaseHelper {
  final Map<String, Map<String, FavoriteBreed>> _rowsByUser = {};

  Map<String, FavoriteBreed> _bucket(String userId) =>
      _rowsByUser.putIfAbsent(userId, () => {});

  @override
  Future<List<FavoriteBreed>> getAllFavorites({String userId = ''}) async {
    final items = _bucket(userId).values.toList()
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return items;
  }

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
  group('Model fromJson & FavoriteBreed SQLite mapping', () {
    test('Breed.fromJson memparsing respons lengkap dogapi.dog dengan benar', () {
      final json = {
        'id': '036feed0-da8a-42c9-ab9a-57449b530b13',
        'type': 'breed',
        'attributes': {
          'name': 'Affenpinscher',
          'description': 'Small playful breed.',
          'hypoallergenic': true,
          'life': {'min': 14, 'max': 16},
          'male_weight': {'min': 4, 'max': 6},
          'origin': {'country': 'Germany', 'region': 'Central Europe'},
          'traits': {
            'energy': 3,
            'apartment_friendly': 5,
            'temperament': ['playful', 'alert'],
          },
          'images': [
            {
              'id': 'img-1',
              'thumb': 'https://images.dogapi.dog/thumb',
              'medium': 'https://images.dogapi.dog/medium',
              'large': 'https://images.dogapi.dog/large',
            },
          ],
        },
        'relationships': {
          'group': {
            'data': {'id': 'grp-1', 'type': 'group'},
          },
        },
      };

      final breed = Breed.fromJson(json, groupName: 'Toy Group');

      expect(breed.id, '036feed0-da8a-42c9-ab9a-57449b530b13');
      expect(breed.name, 'Affenpinscher');
      expect(breed.hypoallergenic, isTrue);
      expect(breed.originCountry, 'Germany');
      expect(breed.lifeSpanLabel, '14 - 16 tahun');
      expect(breed.weightLabel, '4 - 6 kg');
      expect(breed.primaryImageUrl, 'https://images.dogapi.dog/medium');
      expect(breed.groupId, 'grp-1');
      expect(breed.groupName, 'Toy Group');
      expect(breed.traits.apartmentFriendly, 5);
    });

    test('Breed.fromJson tetap aman saat field opsional null atau kosong', () {
      final breed = Breed.fromJson({'id': 'abc', 'attributes': {}});

      expect(breed.id, 'abc');
      expect(breed.name, 'Tanpa Nama');
      expect(breed.hypoallergenic, isFalse);
      expect(breed.primaryImageUrl, isNull);
      expect(breed.originCountry, 'Tidak diketahui');
      expect(breed.lifeSpanLabel, 'Tidak diketahui');
    });

    test('DogGroup.fromJson dan DogFact.fromJson memparsing data dengan benar', () {
      final group = DogGroup.fromJson({
        'id': 'g-1',
        'attributes': {'name': 'Herding Group'},
      });
      final fact = DogFact.fromJson({
        'id': 'f-1',
        'attributes': {'body': 'Anjing memiliki penciuman yang tajam.'},
      });

      expect(group.name, 'Herding Group');
      expect(fact.body, 'Anjing memiliki penciuman yang tajam.');
    });

    test('FavoriteBreed.toMap dan fromMap menjaga detail ras & catatan', () {
      final entry = FavoriteBreed(
        breed: sampleBreeds.first,
        note: 'Ramah apartemen',
        savedAt: DateTime.utc(2026, 12, 11),
      );

      final map = entry.toMap();
      final restored = FavoriteBreed.fromMap(map);

      expect(restored.breed.id, sampleBreeds.first.id);
      expect(restored.breed.name, 'Affenpinscher');
      expect(restored.breed.originCountry, 'Germany');
      expect(restored.breed.groupName, 'Toy Group');
      expect(restored.note, 'Ramah apartemen');
    });
  });

  group('Penyimpanan lokal FavoriteProvider & SettingsProvider', () {
    test('FavoriteProvider menyimpan dan memuat ulang data per user_id', () async {
      final fakeDb = FakeDatabaseHelper();
      final provider = FavoriteProvider(dbHelper: fakeDb);
      final breed = sampleBreeds.first;

      await provider.setUserId('uid-akun-1');
      await provider.toggleFavorite(breed);
      await provider.updateNote(breed.id, 'Cocok untuk apartemen');

      // Simulasikan login akun lain: favorit harus kosong untuk akun baru
      await provider.setUserId('uid-akun-2');
      expect(provider.count, 0);
      expect(provider.isFavorite(breed.id), isFalse);

      // Simulasikan aplikasi ditutup lalu dibuka kembali dengan akun 1
      final reloadedProvider = FavoriteProvider(dbHelper: fakeDb);
      await reloadedProvider.setUserId('uid-akun-1');

      expect(reloadedProvider.isFavorite(breed.id), isTrue);
      expect(reloadedProvider.count, 1);
      expect(reloadedProvider.getNote(breed.id), 'Cocok untuk apartemen');

      await reloadedProvider.removeFavorite(breed.id);
      expect(reloadedProvider.isFavorite(breed.id), isFalse);
    });

    test('SettingsProvider menyimpan preferensi ke SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsProvider(autoLoad: false);
      await settings.loadSettings();

      expect(settings.isDarkMode, isFalse);
      expect(settings.isGridView, isFalse);

      await settings.setDarkMode(true);
      await settings.setGridView(true);

      // Buat instance baru untuk memastikan nilai terbaca kembali
      final reloaded = SettingsProvider(autoLoad: false);
      await reloaded.loadSettings();

      expect(reloaded.isDarkMode, isTrue);
      expect(reloaded.isGridView, isTrue);
    });
  });

  group('BreedProvider dengan fake DogApiService', () {
    test('loadInitialData mengubah status menjadi loaded saat data tersedia', () async {
      final provider = BreedProvider(
        apiService: _StubDogApiService(breeds: sampleBreeds),
        autoLoad: false,
      );

      await provider.loadInitialData();

      expect(provider.status, BreedLoadStatus.loaded);
      expect(provider.breeds.length, sampleBreeds.length);
    });

    test('loadInitialData mengubah status menjadi empty saat data kosong', () async {
      final provider = BreedProvider(
        apiService: _StubDogApiService(breeds: const []),
        autoLoad: false,
      );

      await provider.loadInitialData();

      expect(provider.status, BreedLoadStatus.empty);
    });

    test('loadInitialData mengubah status menjadi error saat gagal', () async {
      final provider = BreedProvider(
        apiService: _StubDogApiService(throwError: true),
        autoLoad: false,
      );

      await provider.loadInitialData();

      expect(provider.status, BreedLoadStatus.error);
      expect(provider.errorMessage, 'Koneksi gagal');
    });

    test('loadMoreBreeds menambahkan data halaman berikutnya tanpa duplikat', () async {
      const extraBreed = Breed(
        id: 'extra-beagle',
        name: 'Beagle',
        description: 'Friendly hound.',
        hypoallergenic: false,
      );
      final provider = BreedProvider(
        apiService: _StubDogApiService(
          breeds: [sampleBreeds.first],
          secondPageBreeds: [extraBreed],
        ),
        autoLoad: false,
      );

      await provider.loadInitialData();
      expect(provider.breeds.length, 1);
      expect(provider.hasMorePages, isTrue);

      await provider.loadMoreBreeds();
      expect(provider.breeds.length, 2);
      expect(provider.breeds.last.name, 'Beagle');
      expect(provider.hasMorePages, isFalse);
    });
  });

  group('AuthService pemetaan pesan error Firebase', () {
    test('mapFirebaseErrorCode menerjemahkan kode error ke Bahasa Indonesia', () {
      expect(
        AuthService.mapFirebaseErrorCode('invalid-credential'),
        contains('Email atau kata sandi salah'),
      );
      expect(
        AuthService.mapFirebaseErrorCode('email-already-in-use'),
        contains('sudah terdaftar'),
      );
      expect(
        AuthService.mapFirebaseErrorCode('weak-password'),
        contains('terlalu lemah'),
      );
      expect(
        AuthService.mapFirebaseErrorCode('network-request-failed'),
        contains('koneksi internet'),
      );
    });
  });
}

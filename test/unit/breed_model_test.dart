import 'package:flutter_test/flutter_test.dart';

import 'package:pawpedia_1009/models/breed.dart';
import 'package:pawpedia_1009/models/dog_fact.dart';
import 'package:pawpedia_1009/models/dog_group.dart';
import 'package:pawpedia_1009/providers/breed_provider.dart';
import 'package:pawpedia_1009/providers/favorite_provider.dart';
import 'package:pawpedia_1009/services/dog_api_service.dart';

class _StubDogApiService extends DogApiService {
  _StubDogApiService({this.breeds = sampleBreeds, this.throwError = false});

  final List<Breed> breeds;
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
    return BreedsPageResult(
      breeds: breeds,
      currentPage: 1,
      nextPage: null,
      totalRecords: breeds.length,
    );
  }
}

void main() {
  group('Model fromJson', () {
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
  });

  group('FavoriteProvider', () {
    test('toggleFavorite, updateNote, dan removeFavorite memperbarui state', () {
      final provider = FavoriteProvider();
      final breed = sampleBreeds.first;

      expect(provider.isFavorite(breed.id), isFalse);

      provider.toggleFavorite(breed);
      expect(provider.isFavorite(breed.id), isTrue);
      expect(provider.count, 1);

      provider.updateNote(breed.id, 'Cocok untuk apartemen');
      expect(provider.getNote(breed.id), 'Cocok untuk apartemen');

      provider.removeFavorite(breed.id);
      expect(provider.isFavorite(breed.id), isFalse);
      expect(provider.getNote(breed.id), '');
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
  });
}

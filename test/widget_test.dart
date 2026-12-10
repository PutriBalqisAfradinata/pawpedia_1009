import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pawpedia_1009/main.dart';
import 'package:pawpedia_1009/models/breed.dart';
import 'package:pawpedia_1009/models/dog_fact.dart';
import 'package:pawpedia_1009/models/dog_group.dart';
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

void main() {
  testWidgets('Halaman login PawPedia 1009 tampil dan bisa validasi form', (
    WidgetTester tester,
  ) async {
    final fakeApi = FakeDogApiService();
    await tester.pumpWidget(PawPediaApp(apiService: fakeApi));

    expect(find.text('PawPedia 1009'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
  });

  testWidgets('Navigasi dari login ke daftar ras API (fake) dan detail berhasil', (
    WidgetTester tester,
  ) async {
    final fakeApi = FakeDogApiService();
    await tester.pumpWidget(PawPediaApp(apiService: fakeApi));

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
  });

  testWidgets('State error tampil saat gagal muat API dan tombol Coba Lagi bekerja', (
    WidgetTester tester,
  ) async {
    final fakeApi = FakeDogApiService(shouldFail: true);
    await tester.pumpWidget(PawPediaApp(apiService: fakeApi));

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
  });
}

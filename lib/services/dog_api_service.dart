import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/breed.dart';
import '../models/dog_fact.dart';
import '../models/dog_group.dart';

class DogApiException implements Exception {
  const DogApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class BreedsPageResult {
  const BreedsPageResult({
    required this.breeds,
    required this.currentPage,
    required this.nextPage,
    required this.totalRecords,
  });

  final List<Breed> breeds;
  final int currentPage;
  final int? nextPage;
  final int totalRecords;
}

class DogApiService {
  DogApiService({
    http.Client? client,
    this.timeoutDuration = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  static const String baseUrl = 'https://dogapi.dog/api/v2';

  final http.Client _client;
  final Duration timeoutDuration;

  Future<BreedsPageResult> fetchBreeds({
    int page = 1,
    int pageSize = 30,
    Map<String, String> groupNamesById = const {},
  }) async {
    final uri = Uri.parse(
      '$baseUrl/breeds?page[number]=$page&page[size]=$pageSize',
    );
    final decoded = await _getJson(uri);

    final rawList = decoded['data'] as List<dynamic>? ?? const [];
    final breeds = rawList
        .whereType<Map<String, dynamic>>()
        .map((item) {
          final parsed = Breed.fromJson(item);
          final resolvedGroup = parsed.groupId != null
              ? groupNamesById[parsed.groupId!]
              : null;
          return resolvedGroup != null
              ? parsed.copyWith(groupName: resolvedGroup)
              : parsed;
        })
        .toList();

    final meta = decoded['meta'] as Map<String, dynamic>?;
    final pagination = meta?['pagination'] as Map<String, dynamic>?;

    final current = (pagination?['current'] as num?)?.toInt() ?? page;
    final next = (pagination?['next'] as num?)?.toInt();
    final records =
        (pagination?['records'] as num?)?.toInt() ?? breeds.length;

    return BreedsPageResult(
      breeds: breeds,
      currentPage: current,
      nextPage: next,
      totalRecords: records,
    );
  }

  Future<List<DogGroup>> fetchGroups() async {
    final uri = Uri.parse('$baseUrl/groups');
    final decoded = await _getJson(uri);
    final rawList = decoded['data'] as List<dynamic>? ?? const [];

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(DogGroup.fromJson)
        .toList();
  }

  Future<DogFact?> fetchRandomFact() async {
    final uri = Uri.parse('$baseUrl/facts?limit=1');
    final decoded = await _getJson(uri);
    final rawList = decoded['data'] as List<dynamic>? ?? const [];
    if (rawList.isEmpty || rawList.first is! Map<String, dynamic>) {
      return null;
    }
    final fact = DogFact.fromJson(rawList.first as Map<String, dynamic>);
    return fact.body.isEmpty ? null : fact;
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeoutDuration);

      if (response.statusCode != 200) {
        throw DogApiException(
          'Gagal memuat data dari server (Kode: ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const DogApiException('Format respons server tidak sesuai.');
      }
      return decoded;
    } on DogApiException {
      rethrow;
    } on SocketException {
      throw const DogApiException(
        'Tidak ada koneksi internet. Periksa jaringan kamu lalu coba lagi.',
      );
    } on TimeoutException {
      throw const DogApiException(
        'Koneksi terlalu lama (timeout). Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const DogApiException(
        'Gagal terhubung ke server. Periksa koneksi internet kamu.',
      );
    } on FormatException {
      throw const DogApiException('Data dari server tidak dapat dibaca.');
    }
  }
}

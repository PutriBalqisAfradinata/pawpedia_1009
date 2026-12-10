import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/breed.dart';
import '../models/dog_fact.dart';
import '../models/dog_group.dart';
import '../services/dog_api_service.dart';

enum BreedLoadStatus { initial, loading, loaded, empty, error }

class BreedProvider extends ChangeNotifier {
  BreedProvider({
    DogApiService? apiService,
    bool autoLoad = true,
  }) : _apiService = apiService ?? DogApiService() {
    if (autoLoad) {
      loadInitialData();
    }
  }

  final DogApiService _apiService;

  final List<Breed> _breeds = [];
  final List<DogGroup> _groups = [];
  DogFact? _dailyFact;

  BreedLoadStatus _status = BreedLoadStatus.initial;
  String? _errorMessage;
  int? _nextPage = 1;
  int _totalRecords = 0;

  String _searchQuery = '';
  String? _selectedGroupId;
  bool _hypoallergenicOnly = false;

  UnmodifiableListView<Breed> get breeds => UnmodifiableListView(_breeds);
  UnmodifiableListView<DogGroup> get groups => UnmodifiableListView(_groups);
  DogFact? get dailyFact => _dailyFact;

  BreedLoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get hasMorePages => _nextPage != null;
  int get totalRecords => _totalRecords;

  String get searchQuery => _searchQuery;
  String? get selectedGroupId => _selectedGroupId;
  bool get hypoallergenicOnly => _hypoallergenicOnly;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedGroupId != null ||
      _hypoallergenicOnly;

  List<Breed> get filteredBreeds {
    final query = _searchQuery.trim().toLowerCase();
    return _breeds.where((breed) {
      if (_hypoallergenicOnly && !breed.hypoallergenic) {
        return false;
      }
      if (_selectedGroupId != null && breed.groupId != _selectedGroupId) {
        return false;
      }
      if (query.isNotEmpty) {
        final nameMatch = breed.name.toLowerCase().contains(query);
        final originMatch = breed.originCountry.toLowerCase().contains(query);
        final groupMatch =
            breed.groupName?.toLowerCase().contains(query) ?? false;
        return nameMatch || originMatch || groupMatch;
      }
      return true;
    }).toList();
  }

  Future<void> loadInitialData() async {
    _status = BreedLoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_groups.isEmpty) {
        try {
          final fetchedGroups = await _apiService.fetchGroups();
          _groups
            ..clear()
            ..addAll(fetchedGroups);
        } on DogApiException {
          // Kelompok bersifat pendukung; tetap lanjut memuat daftar ras utama.
        }
      }

      final groupMap = {for (final g in _groups) g.id: g.name};
      final pageResult = await _apiService.fetchBreeds(
        page: 1,
        groupNamesById: groupMap,
      );

      _breeds
        ..clear()
        ..addAll(pageResult.breeds);
      _nextPage = pageResult.nextPage;
      _totalRecords = pageResult.totalRecords;
      _status = _breeds.isEmpty
          ? BreedLoadStatus.empty
          : BreedLoadStatus.loaded;
      notifyListeners();

      // Muat fakta unik secara terpisah agar tidak menghambat tampilan utama.
      unawaitedFactLoad();
    } on DogApiException catch (e) {
      _errorMessage = e.message;
      _status = BreedLoadStatus.error;
      notifyListeners();
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan saat memuat data ras anjing.';
      _status = BreedLoadStatus.error;
      notifyListeners();
    }
  }

  void unawaitedFactLoad() {
    if (_dailyFact != null) return;
    refreshFact();
  }

  Future<void> refreshFact() async {
    try {
      final fact = await _apiService.fetchRandomFact();
      if (fact != null) {
        _dailyFact = fact;
        notifyListeners();
      }
    } catch (_) {
      // Abaikan jika fakta gagal dimuat agar layar utama tetap tenang.
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setSelectedGroupId(String? groupId) {
    if (_selectedGroupId == groupId) return;
    _selectedGroupId = groupId;
    notifyListeners();
  }

  void setHypoallergenicOnly(bool value) {
    if (_hypoallergenicOnly == value) return;
    _hypoallergenicOnly = value;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedGroupId = null;
    _hypoallergenicOnly = false;
    notifyListeners();
  }
}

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
  String? _loadMoreError;
  bool _isLoadingMore = false;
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
  String? get loadMoreError => _loadMoreError;
  bool get isLoadingMore => _isLoadingMore;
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

  Map<String, String> get _groupMap => {for (final g in _groups) g.id: g.name};

  Future<void> loadInitialData() async {
    _status = BreedLoadStatus.loading;
    _errorMessage = null;
    _loadMoreError = null;
    _isLoadingMore = false;
    notifyListeners();

    try {
      try {
        final fetchedGroups = await _apiService.fetchGroups();
        if (fetchedGroups.isNotEmpty) {
          _groups
            ..clear()
            ..addAll(fetchedGroups);
        }
      } on DogApiException {
        // Jika request /groups sempat timeout di awal, pakai daftar fallback resmi.
      }

      if (_groups.isEmpty) {
        _groups.addAll(DogGroup.defaultGroups);
      }

      final pageResult = await _apiService.fetchBreeds(
        page: 1,
        groupNamesById: _groupMap,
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

      unawaitedFactLoad();

      if (hasActiveFilters && hasMorePages) {
        _loadAllRemainingForFilter();
      }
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

  Future<void> loadMoreBreeds() async {
    if (_isLoadingMore ||
        _nextPage == null ||
        _status != BreedLoadStatus.loaded) {
      return;
    }

    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      final pageResult = await _apiService.fetchBreeds(
        page: _nextPage!,
        groupNamesById: _groupMap,
      );

      final existingIds = {for (final b in _breeds) b.id};
      for (final breed in pageResult.breeds) {
        if (!existingIds.contains(breed.id)) {
          _breeds.add(breed);
          existingIds.add(breed.id);
        }
      }
      _nextPage = pageResult.nextPage;
      _totalRecords = pageResult.totalRecords;
    } on DogApiException catch (e) {
      _loadMoreError = e.message;
    } catch (_) {
      _loadMoreError = 'Gagal memuat halaman berikutnya.';
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Memuat seluruh katalog ras sekaligus di belakang layar saat filter kelompok
  /// atau pencarian diaktifkan agar tidak ada kelompok yang tampak kosong karena
  /// baru memuat halaman 1.
  Future<void> _loadAllRemainingForFilter() async {
    if (_isLoadingMore ||
        _nextPage == null ||
        _status != BreedLoadStatus.loaded) {
      return;
    }

    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      final fullResult = await _apiService.fetchBreeds(
        page: 1,
        pageSize: 300,
        groupNamesById: _groupMap,
      );

      if (fullResult.breeds.isNotEmpty) {
        final existingIds = {for (final b in _breeds) b.id};
        for (final breed in fullResult.breeds) {
          if (!existingIds.contains(breed.id)) {
            _breeds.add(breed);
            existingIds.add(breed.id);
          }
        }
        _nextPage = fullResult.nextPage;
        _totalRecords = fullResult.totalRecords;
      }
    } catch (_) {
      // Abaikan jika gagal; pengguna masih bisa memuat halaman berikutnya secara manual.
    } finally {
      _isLoadingMore = false;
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
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
    if (_searchQuery.trim().isNotEmpty && hasMorePages) {
      _loadAllRemainingForFilter();
    }
  }

  void setSelectedGroupId(String? groupId) {
    if (_selectedGroupId == groupId) return;
    _selectedGroupId = groupId;
    notifyListeners();
    if (_selectedGroupId != null && hasMorePages) {
      _loadAllRemainingForFilter();
    }
  }

  void setHypoallergenicOnly(bool value) {
    if (_hypoallergenicOnly == value) return;
    _hypoallergenicOnly = value;
    notifyListeners();
    if (_hypoallergenicOnly && hasMorePages) {
      _loadAllRemainingForFilter();
    }
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedGroupId = null;
    _hypoallergenicOnly = false;
    notifyListeners();
  }
}

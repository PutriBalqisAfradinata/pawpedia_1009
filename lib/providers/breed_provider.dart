import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/breed.dart';

enum BreedLoadStatus { initial, loading, loaded, empty, error }

class BreedProvider extends ChangeNotifier {
  BreedProvider({List<Breed>? initialBreeds}) {
    final seed = initialBreeds ?? sampleBreeds;
    _breeds.addAll(seed);
    _status = _breeds.isEmpty ? BreedLoadStatus.empty : BreedLoadStatus.loaded;
  }

  final List<Breed> _breeds = [];
  BreedLoadStatus _status = BreedLoadStatus.initial;
  String? _errorMessage;
  String _searchQuery = '';
  bool _hypoallergenicOnly = false;

  UnmodifiableListView<Breed> get breeds => UnmodifiableListView(_breeds);
  BreedLoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get hypoallergenicOnly => _hypoallergenicOnly;

  List<Breed> get filteredBreeds {
    final query = _searchQuery.trim().toLowerCase();
    return _breeds.where((breed) {
      if (_hypoallergenicOnly && !breed.hypoallergenic) {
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

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setHypoallergenicOnly(bool value) {
    if (_hypoallergenicOnly == value) return;
    _hypoallergenicOnly = value;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _hypoallergenicOnly = false;
    notifyListeners();
  }
}

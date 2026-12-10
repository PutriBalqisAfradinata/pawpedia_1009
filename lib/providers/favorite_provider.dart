import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/breed.dart';

class FavoriteProvider extends ChangeNotifier {
  final List<Breed> _favorites = [];
  final Map<String, String> _notes = {};

  UnmodifiableListView<Breed> get favorites => UnmodifiableListView(_favorites);

  int get count => _favorites.length;

  bool isFavorite(String breedId) {
    return _favorites.any((breed) => breed.id == breedId);
  }

  String getNote(String breedId) => _notes[breedId] ?? '';

  void toggleFavorite(Breed breed) {
    final index = _favorites.indexWhere((item) => item.id == breed.id);
    if (index >= 0) {
      _favorites.removeAt(index);
      _notes.remove(breed.id);
    } else {
      _favorites.insert(0, breed);
    }
    notifyListeners();
  }

  void removeFavorite(String breedId) {
    _favorites.removeWhere((item) => item.id == breedId);
    _notes.remove(breedId);
    notifyListeners();
  }

  void updateNote(String breedId, String note) {
    if (!isFavorite(breedId)) return;
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      _notes.remove(breedId);
    } else {
      _notes[breedId] = trimmed;
    }
    notifyListeners();
  }
}

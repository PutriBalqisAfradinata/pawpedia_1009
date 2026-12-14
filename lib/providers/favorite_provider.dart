import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/breed.dart';
import '../services/db_helper.dart';

class FavoriteProvider extends ChangeNotifier {
  FavoriteProvider({
    DatabaseHelper? dbHelper,
    bool autoLoad = false,
  }) : _dbHelper = dbHelper ?? DatabaseHelper.instance {
    if (autoLoad) {
      loadFavorites();
    }
  }

  final DatabaseHelper _dbHelper;

  final List<Breed> _favorites = [];
  final Map<String, String> _notes = {};
  String? _currentUserId;
  bool _isLoading = false;

  UnmodifiableListView<Breed> get favorites => UnmodifiableListView(_favorites);
  int get count => _favorites.length;
  bool get isLoading => _isLoading;
  String? get currentUserId => _currentUserId;

  bool isFavorite(String breedId) {
    return _favorites.any((breed) => breed.id == breedId);
  }

  String getNote(String breedId) => _notes[breedId] ?? '';

  Future<void> setUserId(String? userId) async {
    if (_currentUserId == userId) return;
    _currentUserId = userId;

    if (userId == null || userId.isEmpty) {
      _favorites.clear();
      _notes.clear();
      _isLoading = false;
      notifyListeners();
      return;
    }

    await loadFavorites();
  }

  Future<void> loadFavorites() async {
    final userId = _currentUserId;
    if (userId == null || userId.isEmpty) {
      _favorites.clear();
      _notes.clear();
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final savedEntries = await _dbHelper.getAllFavorites(userId: userId);
      if (_currentUserId != userId) return;
      _favorites
        ..clear()
        ..addAll(savedEntries.map((entry) => entry.breed));
      _notes.clear();
      for (final entry in savedEntries) {
        if (entry.note.trim().isNotEmpty) {
          _notes[entry.breed.id] = entry.note.trim();
        }
      }
    } catch (_) {
      // Tetap gunakan memori lokal jika database platform tidak tersedia.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleFavorite(Breed breed) async {
    final index = _favorites.indexWhere((item) => item.id == breed.id);
    if (index >= 0) {
      await removeFavorite(breed.id);
      return false;
    } else {
      await addFavorite(breed);
      return true;
    }
  }

  Future<void> addFavorite(Breed breed, {String note = ''}) async {
    final userId = _currentUserId ?? '';
    final existingIndex = _favorites.indexWhere((item) => item.id == breed.id);
    final trimmedNote = note.trim();

    if (existingIndex >= 0) {
      _favorites[existingIndex] = breed;
    } else {
      _favorites.insert(0, breed);
    }

    if (trimmedNote.isNotEmpty) {
      _notes[breed.id] = trimmedNote;
    }
    notifyListeners();

    try {
      await _dbHelper.insertFavorite(
        breed,
        userId: userId,
        note: trimmedNote,
      );
    } catch (_) {}
  }

  Future<void> removeFavorite(String breedId) async {
    final userId = _currentUserId ?? '';
    _favorites.removeWhere((item) => item.id == breedId);
    _notes.remove(breedId);
    notifyListeners();

    try {
      await _dbHelper.deleteFavorite(breedId, userId: userId);
    } catch (_) {}
  }

  Future<void> updateNote(String breedId, String note) async {
    if (!isFavorite(breedId)) return;
    final userId = _currentUserId ?? '';
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      _notes.remove(breedId);
    } else {
      _notes[breedId] = trimmed;
    }
    notifyListeners();

    try {
      await _dbHelper.updateFavoriteNote(breedId, trimmed, userId: userId);
    } catch (_) {}
  }
}

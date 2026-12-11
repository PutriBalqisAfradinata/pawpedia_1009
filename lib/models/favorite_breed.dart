import 'dart:convert';

import 'breed.dart';

class FavoriteBreed {
  const FavoriteBreed({
    required this.breed,
    this.note = '',
    required this.savedAt,
  });

  final Breed breed;
  final String note;
  final DateTime savedAt;

  Map<String, Object?> toMap() {
    return {
      'id': breed.id,
      'name': breed.name,
      'description': breed.description,
      'image_url': breed.primaryImageUrl,
      'group_id': breed.groupId,
      'group_name': breed.groupName,
      'hypoallergenic': breed.hypoallergenic ? 1 : 0,
      'note': note,
      'saved_at': savedAt.toIso8601String(),
      'raw_json': jsonEncode(breed.toJson()),
    };
  }

  factory FavoriteBreed.fromMap(Map<String, Object?> map) {
    final groupName = map['group_name'] as String?;
    final rawJson = map['raw_json'] as String?;
    Breed parsedBreed;

    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
        parsedBreed = Breed.fromJson(decoded, groupName: groupName);
      } catch (_) {
        parsedBreed = _fallbackBreedFromColumns(map, groupName);
      }
    } else {
      parsedBreed = _fallbackBreedFromColumns(map, groupName);
    }

    final rawSavedAt = map['saved_at'] as String?;
    final savedAt =
        (rawSavedAt != null ? DateTime.tryParse(rawSavedAt) : null) ??
        DateTime.fromMillisecondsSinceEpoch(0);

    return FavoriteBreed(
      breed: parsedBreed,
      note: (map['note'] as String?) ?? '',
      savedAt: savedAt,
    );
  }

  static Breed _fallbackBreedFromColumns(
    Map<String, Object?> map,
    String? groupName,
  ) {
    final imageUrl = map['image_url'] as String?;
    return Breed(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] as String?) ?? 'Tanpa Nama',
      description: (map['description'] as String?) ?? '',
      hypoallergenic: (map['hypoallergenic'] as int? ?? 0) == 1,
      groupId: map['group_id'] as String?,
      groupName: groupName,
      images: imageUrl != null && imageUrl.isNotEmpty
          ? [BreedImage(id: 'local', medium: imageUrl, url: imageUrl)]
          : const [],
    );
  }
}

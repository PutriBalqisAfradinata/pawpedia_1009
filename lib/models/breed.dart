class RangeValue {
  const RangeValue({this.min, this.max});

  final num? min;
  final num? max;

  factory RangeValue.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const RangeValue();
    return RangeValue(
      min: _parseNum(json['min']),
      max: _parseNum(json['max']),
    );
  }

  Map<String, dynamic> toJson() => {'min': min, 'max': max};

  String format(String unit) {
    if (min != null && max != null) {
      return '$min - $max $unit';
    }
    if (min != null) return '$min $unit';
    if (max != null) return '$max $unit';
    return 'Tidak diketahui';
  }
}

class BreedOrigin {
  const BreedOrigin({this.era, this.region, this.country});

  final String? era;
  final String? region;
  final String? country;

  factory BreedOrigin.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const BreedOrigin();
    return BreedOrigin(
      era: json['era'] as String?,
      region: json['region'] as String?,
      country: json['country'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'era': era,
    'region': region,
    'country': country,
  };
}

class BreedCoat {
  const BreedCoat({this.type, this.length, this.colors = const []});

  final String? type;
  final String? length;
  final List<String> colors;

  factory BreedCoat.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const BreedCoat();
    return BreedCoat(
      type: json['type'] as String?,
      length: json['length'] as String?,
      colors: _parseStringList(json['colors']),
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'length': length,
    'colors': colors,
  };
}

class BreedTraits {
  const BreedTraits({
    this.energy,
    this.barking,
    this.drooling,
    this.grooming,
    this.shedding,
    this.trainability,
    this.apartmentFriendly,
    this.goodWithChildren,
    this.goodWithDogs,
    this.goodWithStrangers,
    this.exerciseMinutes,
    this.temperament = const [],
  });

  final int? energy;
  final int? barking;
  final int? drooling;
  final int? grooming;
  final int? shedding;
  final int? trainability;
  final int? apartmentFriendly;
  final int? goodWithChildren;
  final int? goodWithDogs;
  final int? goodWithStrangers;
  final int? exerciseMinutes;
  final List<String> temperament;

  factory BreedTraits.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const BreedTraits();
    return BreedTraits(
      energy: _parseInt(json['energy']),
      barking: _parseInt(json['barking']),
      drooling: _parseInt(json['drooling']),
      grooming: _parseInt(json['grooming']),
      shedding: _parseInt(json['shedding']),
      trainability: _parseInt(json['trainability']),
      apartmentFriendly: _parseInt(json['apartment_friendly']),
      goodWithChildren: _parseInt(json['good_with_children']),
      goodWithDogs: _parseInt(json['good_with_dogs']),
      goodWithStrangers: _parseInt(json['good_with_strangers']),
      exerciseMinutes: _parseInt(json['exercise_minutes']),
      temperament: _parseStringList(json['temperament']),
    );
  }

  Map<String, dynamic> toJson() => {
    'energy': energy,
    'barking': barking,
    'drooling': drooling,
    'grooming': grooming,
    'shedding': shedding,
    'trainability': trainability,
    'apartment_friendly': apartmentFriendly,
    'good_with_children': goodWithChildren,
    'good_with_dogs': goodWithDogs,
    'good_with_strangers': goodWithStrangers,
    'exercise_minutes': exerciseMinutes,
    'temperament': temperament,
  };

  bool get hasAnyScore =>
      energy != null ||
      trainability != null ||
      apartmentFriendly != null ||
      goodWithChildren != null ||
      grooming != null ||
      shedding != null;
}

class BreedImage {
  const BreedImage({
    required this.id,
    this.url,
    this.thumb,
    this.medium,
    this.large,
    this.author,
    this.license,
  });

  final String id;
  final String? url;
  final String? thumb;
  final String? medium;
  final String? large;
  final String? author;
  final String? license;

  factory BreedImage.fromJson(Map<String, dynamic> json) {
    final attribution = json['attribution'] as Map<String, dynamic>?;
    return BreedImage(
      id: (json['id'] ?? '').toString(),
      url: json['url'] as String?,
      thumb: json['thumb'] as String?,
      medium: json['medium'] as String?,
      large: json['large'] as String?,
      author: attribution?['author'] as String?,
      license: attribution?['license'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'url': url,
    'thumb': thumb,
    'medium': medium,
    'large': large,
    'attribution': {'author': author, 'license': license},
  };

  String? get bestCardUrl => medium ?? thumb ?? url ?? large;
  String? get bestDetailUrl => large ?? medium ?? url ?? thumb;
}

class Breed {
  const Breed({
    required this.id,
    required this.name,
    required this.description,
    required this.hypoallergenic,
    this.life = const RangeValue(),
    this.maleWeight = const RangeValue(),
    this.femaleWeight = const RangeValue(),
    this.maleHeight = const RangeValue(),
    this.femaleHeight = const RangeValue(),
    this.origin = const BreedOrigin(),
    this.coat = const BreedCoat(),
    this.traits = const BreedTraits(),
    this.otherNames = const [],
    this.recognizedBy = const [],
    this.images = const [],
    this.groupId,
    this.groupName,
  });

  final String id;
  final String name;
  final String description;
  final bool hypoallergenic;
  final RangeValue life;
  final RangeValue maleWeight;
  final RangeValue femaleWeight;
  final RangeValue maleHeight;
  final RangeValue femaleHeight;
  final BreedOrigin origin;
  final BreedCoat coat;
  final BreedTraits traits;
  final List<String> otherNames;
  final List<String> recognizedBy;
  final List<BreedImage> images;
  final String? groupId;
  final String? groupName;

  factory Breed.fromJson(Map<String, dynamic> json, {String? groupName}) {
    final attributes =
        (json['attributes'] as Map<String, dynamic>?) ??
        const <String, dynamic>{};
    final relationships = json['relationships'] as Map<String, dynamic>?;
    final groupData =
        (relationships?['group'] as Map<String, dynamic>?)?['data']
            as Map<String, dynamic>?;
    final rawImages = attributes['images'] as List<dynamic>? ?? const [];

    return Breed(
      id: (json['id'] ?? '').toString(),
      name: (attributes['name'] as String?)?.trim().isNotEmpty == true
          ? (attributes['name'] as String).trim()
          : 'Tanpa Nama',
      description:
          (attributes['description'] as String?)?.trim().isNotEmpty == true
          ? (attributes['description'] as String).trim()
          : 'Deskripsi belum tersedia.',
      hypoallergenic: attributes['hypoallergenic'] == true,
      life: RangeValue.fromJson(attributes['life'] as Map<String, dynamic>?),
      maleWeight: RangeValue.fromJson(
        attributes['male_weight'] as Map<String, dynamic>?,
      ),
      femaleWeight: RangeValue.fromJson(
        attributes['female_weight'] as Map<String, dynamic>?,
      ),
      maleHeight: RangeValue.fromJson(
        attributes['male_height'] as Map<String, dynamic>?,
      ),
      femaleHeight: RangeValue.fromJson(
        attributes['female_height'] as Map<String, dynamic>?,
      ),
      origin: BreedOrigin.fromJson(
        attributes['origin'] as Map<String, dynamic>?,
      ),
      coat: BreedCoat.fromJson(attributes['coat'] as Map<String, dynamic>?),
      traits: BreedTraits.fromJson(
        attributes['traits'] as Map<String, dynamic>?,
      ),
      otherNames: _parseStringList(attributes['other_names']),
      recognizedBy: _parseStringList(attributes['recognized_by']),
      images: rawImages
          .whereType<Map<String, dynamic>>()
          .map(BreedImage.fromJson)
          .toList(),
      groupId: groupData?['id']?.toString(),
      groupName: groupName,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': 'breed',
    'attributes': {
      'name': name,
      'description': description,
      'hypoallergenic': hypoallergenic,
      'life': life.toJson(),
      'male_weight': maleWeight.toJson(),
      'female_weight': femaleWeight.toJson(),
      'male_height': maleHeight.toJson(),
      'female_height': femaleHeight.toJson(),
      'origin': origin.toJson(),
      'coat': coat.toJson(),
      'traits': traits.toJson(),
      'other_names': otherNames,
      'recognized_by': recognizedBy,
      'images': images.map((img) => img.toJson()).toList(),
    },
    'relationships': {
      'group': {
        'data': groupId != null ? {'id': groupId, 'type': 'group'} : null,
      },
    },
  };

  Breed copyWith({String? groupName}) {
    return Breed(
      id: id,
      name: name,
      description: description,
      hypoallergenic: hypoallergenic,
      life: life,
      maleWeight: maleWeight,
      femaleWeight: femaleWeight,
      maleHeight: maleHeight,
      femaleHeight: femaleHeight,
      origin: origin,
      coat: coat,
      traits: traits,
      otherNames: otherNames,
      recognizedBy: recognizedBy,
      images: images,
      groupId: groupId,
      groupName: groupName ?? this.groupName,
    );
  }

  String? get primaryImageUrl =>
      images.isNotEmpty ? images.first.bestCardUrl : null;

  String? get detailImageUrl =>
      images.isNotEmpty ? images.first.bestDetailUrl : null;

  String get originCountry => origin.country ?? 'Tidak diketahui';

  String get lifeSpanLabel => life.format('tahun');

  String get weightLabel {
    if (maleWeight.min != null || maleWeight.max != null) {
      return maleWeight.format('kg');
    }
    return femaleWeight.format('kg');
  }

  String get heightLabel {
    if (maleHeight.min != null || maleHeight.max != null) {
      return maleHeight.format('cm');
    }
    return femaleHeight.format('cm');
  }
}

num? _parseNum(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value);
  return null;
}

int? _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

List<String> _parseStringList(dynamic value) {
  if (value is List) {
    return value
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return const [];
}

/// Data contoh sementara sebelum integrasi REST API (dogapi.dog) di Fase 3.
const List<Breed> sampleBreeds = [
  Breed(
    id: '036feed0-da8a-42c9-ab9a-57449b530b13',
    name: 'Affenpinscher',
    description:
        'Affenpinscher adalah ras anjing kecil dan ceria yang berasal dari Jerman. Cerdas, energik, penuh kasih sayang, dan cocok sebagai anjing pendamping di apartemen.',
    hypoallergenic: true,
    life: RangeValue(min: 14, max: 16),
    maleWeight: RangeValue(min: 4, max: 6),
    maleHeight: RangeValue(min: 23, max: 29),
    origin: BreedOrigin(
      country: 'Germany',
      region: 'Central Europe',
      era: '17th century',
    ),
    coat: BreedCoat(
      type: 'wire',
      length: 'short',
      colors: ['black', 'gray', 'silver', 'red'],
    ),
    traits: BreedTraits(
      energy: 3,
      trainability: 3,
      apartmentFriendly: 5,
      goodWithChildren: 3,
      grooming: 3,
      shedding: 2,
      temperament: ['confident', 'curious', 'playful', 'alert'],
    ),
    otherNames: ['Monkey Terrier', 'Affen'],
    groupName: 'Toy Group',
  ),
  Breed(
    id: 'sample-golden-retriever',
    name: 'Golden Retriever',
    description:
        'Golden Retriever dikenal ramah, cerdas, dan setia. Ras ini sangat populer sebagai anjing keluarga karena sifatnya yang lembut dan mudah dilatih.',
    hypoallergenic: false,
    life: RangeValue(min: 10, max: 12),
    maleWeight: RangeValue(min: 29, max: 34),
    maleHeight: RangeValue(min: 56, max: 61),
    origin: BreedOrigin(country: 'Scotland', region: 'Northern Europe'),
    coat: BreedCoat(type: 'double', length: 'medium', colors: ['golden']),
    traits: BreedTraits(
      energy: 4,
      trainability: 5,
      apartmentFriendly: 2,
      goodWithChildren: 5,
      grooming: 3,
      shedding: 4,
      temperament: ['friendly', 'intelligent', 'devoted'],
    ),
    groupName: 'Sporting Group',
  ),
  Breed(
    id: 'sample-poodle',
    name: 'Poodle',
    description:
        'Poodle merupakan salah satu ras anjing paling cerdas dengan bulu keriting yang jarang rontok, menjadikannya pilihan populer bagi pemilik yang sensitif terhadap alergi.',
    hypoallergenic: true,
    life: RangeValue(min: 12, max: 15),
    maleWeight: RangeValue(min: 20, max: 32),
    maleHeight: RangeValue(min: 45, max: 60),
    origin: BreedOrigin(country: 'Germany / France', region: 'Western Europe'),
    coat: BreedCoat(
      type: 'curly',
      length: 'long',
      colors: ['white', 'black', 'apricot'],
    ),
    traits: BreedTraits(
      energy: 4,
      trainability: 5,
      apartmentFriendly: 4,
      goodWithChildren: 4,
      grooming: 5,
      shedding: 1,
      temperament: ['intelligent', 'active', 'proud'],
    ),
    groupName: 'Non-Sporting Group',
  ),
];

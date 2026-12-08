class Breed {
  const Breed({
    required this.id,
    required this.name,
    required this.description,
    required this.hypoallergenic,
    this.originCountry,
    this.lifeMin,
    this.lifeMax,
    this.maleWeightMin,
    this.maleWeightMax,
    this.imageUrl,
    this.groupName,
  });

  final String id;
  final String name;
  final String description;
  final bool hypoallergenic;
  final String? originCountry;
  final int? lifeMin;
  final int? lifeMax;
  final int? maleWeightMin;
  final int? maleWeightMax;
  final String? imageUrl;
  final String? groupName;

  String get lifeSpanLabel {
    if (lifeMin != null && lifeMax != null) {
      return '$lifeMin - $lifeMax tahun';
    }
    return 'Tidak diketahui';
  }

  String get weightLabel {
    if (maleWeightMin != null && maleWeightMax != null) {
      return '$maleWeightMin - $maleWeightMax kg';
    }
    return 'Tidak diketahui';
  }
}

/// Data contoh sementara untuk menguji navigasi & passing data di Fase 1.
/// Akan diganti dengan data REST API (dogapi.dog) di Fase 3.
const List<Breed> sampleBreeds = [
  Breed(
    id: '036feed0-da8a-42c9-ab9a-57449b530b13',
    name: 'Affenpinscher',
    description:
        'Affenpinscher adalah ras anjing kecil dan ceria yang berasal dari Jerman. Cerdas, energik, penuh kasih sayang, dan cocok sebagai anjing pendamping di apartemen.',
    hypoallergenic: true,
    originCountry: 'Germany',
    lifeMin: 14,
    lifeMax: 16,
    maleWeightMin: 4,
    maleWeightMax: 6,
    groupName: 'Toy Group',
  ),
  Breed(
    id: 'sample-golden-retriever',
    name: 'Golden Retriever',
    description:
        'Golden Retriever dikenal ramah, cerdas, dan setia. Ras ini sangat populer sebagai anjing keluarga karena sifatnya yang lembut dan mudah dilatih.',
    hypoallergenic: false,
    originCountry: 'Scotland',
    lifeMin: 10,
    lifeMax: 12,
    maleWeightMin: 29,
    maleWeightMax: 34,
    groupName: 'Sporting Group',
  ),
  Breed(
    id: 'sample-poodle',
    name: 'Poodle',
    description:
        'Poodle merupakan salah satu ras anjing paling cerdas dengan bulu keriting yang jarang rontok, menjadikannya pilihan populer bagi pemilik yang sensitif terhadap alergi.',
    hypoallergenic: true,
    originCountry: 'Germany / France',
    lifeMin: 12,
    lifeMax: 15,
    maleWeightMin: 20,
    maleWeightMax: 32,
    groupName: 'Non-Sporting Group',
  ),
];

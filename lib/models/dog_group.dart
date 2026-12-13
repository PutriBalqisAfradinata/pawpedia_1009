class DogGroup {
  const DogGroup({required this.id, required this.name});

  final String id;
  final String name;

  factory DogGroup.fromJson(Map<String, dynamic> json) {
    final attributes =
        (json['attributes'] as Map<String, dynamic>?) ??
        const <String, dynamic>{};
    return DogGroup(
      id: (json['id'] ?? '').toString(),
      name: (attributes['name'] as String?)?.trim().isNotEmpty == true
          ? (attributes['name'] as String).trim()
          : 'Kelompok Lainnya',
    );
  }

  /// Daftar kelompok resmi Dog API v2 sebagai fallback jika request awal /groups
  /// sempat gagal/timeout saat koneksi baru menyala.
  static const List<DogGroup> defaultGroups = [
    DogGroup(
      id: 'ab110192-e41b-43ff-a630-f7aee156b33a',
      name: 'Sporting Group',
    ),
    DogGroup(id: 'be0147df-7755-4228-b132-2518c0c6d10d', name: 'Hound Group'),
    DogGroup(id: '56081cf0-fdf2-4114-9bf7-23a3f5b6af91', name: 'Working Group'),
    DogGroup(id: '1bbf373b-1937-4e73-9863-45385daa4979', name: 'Terrier Group'),
    DogGroup(id: 'f56dc4b1-ba1a-4454-8ce2-bd5d41404a0c', name: 'Toy Group'),
    DogGroup(
      id: '7f6ea988-366a-4e20-b4ba-4d04274fea61',
      name: 'Non-Sporting Group',
    ),
    DogGroup(id: 'b8e4e89d-057f-432a-9e58-0b85b29b693c', name: 'Herding Group'),
    DogGroup(
      id: '8000793f-a1ae-4ec4-8d55-ef83f1f644e5',
      name: 'Foundation Stock Service',
    ),
    DogGroup(
      id: 'd4b72541-a1c6-46d7-b13c-709e148c7884',
      name: 'Miscellaneous Class',
    ),
  ];
}

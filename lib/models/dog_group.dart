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
}

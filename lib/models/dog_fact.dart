class DogFact {
  const DogFact({required this.id, required this.body});

  final String id;
  final String body;

  factory DogFact.fromJson(Map<String, dynamic> json) {
    final attributes =
        (json['attributes'] as Map<String, dynamic>?) ??
        const <String, dynamic>{};
    return DogFact(
      id: (json['id'] ?? '').toString(),
      body: (attributes['body'] as String?)?.trim() ?? '',
    );
  }
}

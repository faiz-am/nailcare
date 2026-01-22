class History {
  final int id;
  final String imageUrl;
  final DateTime createdAt;

  History({
    required this.id,
    required this.imageUrl,
    required this.createdAt,
  });

  factory History.fromJson(Map<String, dynamic> json) {
    return History(
      id: json["id"],
      imageUrl: json["image_url"],
      createdAt: DateTime.parse(json["created_at"]),
    );
  }
}

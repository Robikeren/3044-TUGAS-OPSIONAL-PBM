class DiaryEntry {
  final String id;
  final String photoUrl;
  final String caption;
  final String mood;
  final DateTime createdAt;

  DiaryEntry({
    required this.id,
    required this.photoUrl,
    required this.caption,
    required this.mood,
    required this.createdAt,
  });

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'],
      photoUrl: json['photo_url'],
      caption: json['caption'] ?? '',
      mood: json['mood'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'photo_url': photoUrl,
      'caption': caption,
      'mood': mood,
    };
  }
}

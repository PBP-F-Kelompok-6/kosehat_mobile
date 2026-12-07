class EducationArticle {
  final int id;
  final String title;
  final String snippet;
  final String content;
  final int readTimeMinutes;
  final String category;
  final String createdAt;

  const EducationArticle({
    required this.id,
    required this.title,
    required this.snippet,
    required this.content,
    required this.readTimeMinutes,
    required this.category,
    required this.createdAt,
  });

  factory EducationArticle.fromJson(Map<String, dynamic> json) {
    return EducationArticle(
      id: (json['id'] as num).toInt(),
      title: json['title']?.toString() ?? '',
      snippet: json['snippet']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      readTimeMinutes: (json['read_time_minutes'] as num?)?.toInt() ?? 0,
      category: json['category']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

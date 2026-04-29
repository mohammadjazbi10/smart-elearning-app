class Course {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String category;
  final String instructor;
  final int totalDuration;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.category,
    required this.instructor,
    required this.totalDuration,
  });

  factory Course.fromMap(String id, Map<String, dynamic> data) {
    return Course(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      thumbnailUrl: data['thumbnailUrl'] ?? '',
      category: data['category'] ?? 'General',
      instructor: data['instructor'] ?? 'Unknown',
      totalDuration: data['totalDuration'] ?? 0,
    );
  }
}
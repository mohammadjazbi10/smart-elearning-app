class LearningMaterial {
  final String id;
  final String courseId;
  final String title;
  final String type;        // "video" or "pdf"
  final String url;
  final int order;
  final int? duration;      // in minutes for videos

  LearningMaterial({
    required this.id,
    required this.courseId,
    required this.title,
    required this.type,
    required this.url,
    required this.order,
    this.duration,
  });

  factory LearningMaterial.fromMap(String id, Map<String, dynamic> data) {
    return LearningMaterial(
      id: id,
      courseId: data['courseId'] ?? '',
      title: data['title'] ?? '',
      type: data['type'] ?? 'video',
      url: data['url'] ?? '',
      order: data['order'] ?? 0,
      duration: data['duration'],
    );
  }
}
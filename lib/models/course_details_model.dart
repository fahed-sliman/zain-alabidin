class CourseDetailsModel {
  final String id;
  final String title;
  final String description;
  final String schedule;
  final String status;
  final bool isRegistered;
  final String category;

  const CourseDetailsModel({
    required this.id,
    required this.title,
    required this.description,
    required this.schedule,
    required this.status,
    required this.isRegistered,
    required this.category,
  });
}
class RecitationTask {
  final String title;
  final String ayatsRange;
  final String surahName;

  const RecitationTask({
    required this.title,
    required this.ayatsRange,
    required this.surahName,
  });
}

class CourseModel {
  final String id;
  final String title;
  final String teacherName;
  final String schedule;
  final String status;

  const CourseModel({
    required this.id,
    required this.title,
    required this.teacherName,
    required this.schedule,
    required this.status,
  });
}

class AnnouncementModel {
  final String id;
  final String title;
  final String description;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.description,
  });
}

class DashboardData {
  final String childName;
  final String avatarPath;
  final RecitationTask recentRecitation;
  final RecitationTask currentHomework;
  final List<CourseModel> activeCourses;
  final List<AnnouncementModel> recentAnnouncements;

  const DashboardData({
    required this.childName,
    required this.avatarPath,
    required this.recentRecitation,
    required this.currentHomework,
    required this.activeCourses,
    required this.recentAnnouncements,
  });
}
import 'package:equatable/equatable.dart';

class RecitationTask extends Equatable {
  final String title;
  final String ayatsRange;
  final String surahName;

  const RecitationTask({
    required this.title,
    required this.ayatsRange,
    required this.surahName,
  });

  factory RecitationTask.fromJson(Map<String, dynamic> json) {
    return RecitationTask(
      title: json['title'] as String? ?? '',
      ayatsRange: json['ayats_range'] as String? ?? '',
      surahName: json['surah_name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'ayats_range': ayatsRange,
      'surah_name': surahName,
    };
  }

  @override
  List<Object?> get props => [title, ayatsRange, surahName];
}

class CourseModel extends Equatable {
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

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      teacherName: json['teacher_name'] as String? ?? '',
      schedule: json['schedule'] as String? ?? '',
      status: json['status'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'teacher_name': teacherName,
      'schedule': schedule,
      'status': status,
    };
  }

  @override
  List<Object?> get props => [id, title, teacherName, schedule, status];
}

class AnnouncementModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String date;
  final String category;
  final String imagePath;
  final bool isPinned;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.description,
    this.date = '',
    this.category = '',
    this.imagePath = '',
    this.isPinned = false,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      date: json['date'] as String? ?? '',
      category: json['category'] as String? ?? '',
      imagePath: json['image_path'] as String? ?? '',
      isPinned: json['is_pinned'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date,
      'category': category,
      'image_path': imagePath,
      'is_pinned': isPinned,
    };
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    date,
    category,
    imagePath,
    isPinned,
  ];
}

class DashboardData extends Equatable {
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

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      childName: json['child_name'] as String? ?? '',
      avatarPath: json['avatar_path'] as String? ?? '',
      recentRecitation: RecitationTask.fromJson(json['recent_recitation'] as Map<String, dynamic>? ?? {}),
      currentHomework: RecitationTask.fromJson(json['current_homework'] as Map<String, dynamic>? ?? {}),
      activeCourses: (json['active_courses'] as List<dynamic>? ?? [])
          .map((e) => CourseModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentAnnouncements: (json['recent_announcements'] as List<dynamic>? ?? [])
          .map((e) => AnnouncementModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'child_name': childName,
      'avatar_path': avatarPath,
      'recent_recitation': recentRecitation.toJson(),
      'current_homework': currentHomework.toJson(),
      'active_courses': activeCourses.map((e) => e.toJson()).toList(),
      'recent_announcements': recentAnnouncements.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
        childName,
        avatarPath,
        recentRecitation,
        currentHomework,
        activeCourses,
        recentAnnouncements,
      ];
}
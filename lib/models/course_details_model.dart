import 'package:equatable/equatable.dart';

class CourseDetailsModel extends Equatable {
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

  factory CourseDetailsModel.fromJson(Map<String, dynamic> json) {
    return CourseDetailsModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      schedule: json['schedule'] as String? ?? '',
      status: json['status'] as String? ?? '',
      isRegistered: json['is_registered'] as bool? ?? false,
      category: json['category'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'schedule': schedule,
      'status': status,
      'is_registered': isRegistered,
      'category': category,
    };
  }

  @override
  List<Object?> get props => [id, title, description, schedule, status, isRegistered, category];
}
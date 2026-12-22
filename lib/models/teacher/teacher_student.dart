import 'package:equatable/equatable.dart';

class TeacherStudent extends Equatable {
  final String id;
  final String name;
  final String imageUrl;

  const TeacherStudent({
    required this.id,
    required this.name,
    this.imageUrl = '',
  });

  @override
  List<Object?> get props => [id, name, imageUrl];
}

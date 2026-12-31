import 'package:equatable/equatable.dart';

class TeacherProfile extends Equatable {
  final String id;
  final String name;
  final String email;
  final String dateOfJoin;

  const TeacherProfile({
    required this.id,
    required this.name,
    required this.email,
    this.dateOfJoin = '',
  });

  @override
  List<Object?> get props => [id, name, email, dateOfJoin];
}

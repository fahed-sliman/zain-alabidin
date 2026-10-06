import 'package:equatable/equatable.dart';

class ParentModel extends Equatable {
  final String name;
  final String email;
  final String registrationDate;

  const ParentModel({
    required this.name,
    required this.email,
    required this.registrationDate,
  });

  /// Used until the account API supplies the registered name.
  static const String defaultName = 'محمد السعيد';

  factory ParentModel.fromJson(Map<String, dynamic> json) {
    return ParentModel(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      registrationDate: json['registration_date'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'registration_date': registrationDate,
    };
  }

  @override
  List<Object?> get props => [name, email, registrationDate];
}

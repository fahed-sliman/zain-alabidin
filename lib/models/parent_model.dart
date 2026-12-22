import 'package:equatable/equatable.dart';

import 'user_summary.dart';

/// The signed-in parent's account, as returned by `GET /users/profile`
/// (`profile.account`).
class ParentModel extends Equatable {
  final String name;
  final String email;
  final String dateOfJoin;

  const ParentModel({
    required this.name,
    required this.email,
    required this.dateOfJoin,
  });

  const ParentModel.empty() : name = '', email = '', dateOfJoin = '';

  /// Accepts the whole `{account: {...}}` envelope or a bare account object.
  factory ParentModel.fromJson(Map<String, dynamic> json) {
    return ParentModel.fromUser(UserSummary.fromJson(json));
  }

  factory ParentModel.fromUser(UserSummary user) {
    return ParentModel(
      name: user.displayName.isEmpty ? user.name : user.displayName,
      email: user.email,
      dateOfJoin: user.dateOfJoin,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'email': email, 'dateOfJoin': dateOfJoin};
  }

  @override
  List<Object?> get props => [name, email, dateOfJoin];
}

import 'package:equatable/equatable.dart';

import '../core/utils/date_time_ext.dart';
import '../core/utils/json_reader.dart';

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
    final account = json.containsKey('account')
        ? jsonObject(json, ['account'])
        : json;

    return ParentModel(
      name: jsonString(account, ['name', 'fullName', 'full_name']),
      email: jsonString(account, ['email']),
      dateOfJoin: displayDate(
        jsonString(account, [
          'dateOfJoin',
          'date_of_join',
          'createdAt',
          'created_at',
        ]),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'email': email, 'dateOfJoin': dateOfJoin};
  }

  @override
  List<Object?> get props => [name, email, dateOfJoin];
}

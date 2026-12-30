import 'package:equatable/equatable.dart';

/// A user-presentable failure. Carried by cubit states so views can render
/// [AppErrorState] with a retry action (plan D15).
class Failure extends Equatable {
  final String message;
  final int? statusCode;
  final bool isNetwork;

  const Failure(this.message, {this.statusCode, this.isNetwork = false});

  @override
  List<Object?> get props => [message, statusCode, isNetwork];
}

import 'package:equatable/equatable.dart';

abstract class AppState extends Equatable {
  const AppState();

  @override
  List<Object?> get props => [];
}

class AppInitialState extends AppState {}

class AppNavigateToOnboarding extends AppState {}

class AppNavigateToLogin extends AppState {}

class AppNavigateToAdmin extends AppState {}

class AppNavigateToTeacher extends AppState {}

class AppNavigateToSelectChild extends AppState {}

class AppNavigateToHome extends AppState {
  final String childId;

  const AppNavigateToHome(this.childId);

  @override
  List<Object?> get props => [childId];
}

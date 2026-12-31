import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/users_repository.dart';
import 'app_state.dart';

class AppCubit extends Cubit<AppState> {
  final StorageService _storageService;
  final AuthService _authService;
  final UsersRepository? _users;

  AppCubit({
    required StorageService storageService,
    required AuthService authService,
    UsersRepository? users,
  }) : _storageService = storageService,
       _authService = authService,
       _users = users,
       super(AppInitialState());

  Future<void> checkInitialRoute() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (isClosed) return;

    if (_storageService.showOnboarding) {
      emit(AppNavigateToOnboarding());
      return;
    }

    if (!await _authService.isAuthenticated()) {
      if (isClosed) return;
      emit(AppNavigateToLogin());
      return;
    }

    // `/users/get_current_user` is the authoritative role source on startup;
    // `/users/verify-otp` only seeds the role for the first navigation.
    await _refreshRoleFromCurrentUser();
    if (isClosed) return;

    if (await _authService.isAdmin()) {
      if (isClosed) return;
      emit(AppNavigateToAdmin());
      return;
    }

    if (await _authService.isTeacher()) {
      if (isClosed) return;
      emit(AppNavigateToTeacher());
      return;
    }

    final childId = await _authService.readStudentId();
    if (isClosed) return;
    if (childId != null && childId.isNotEmpty) {
      emit(AppNavigateToHome(childId));
    } else {
      emit(AppNavigateToSelectChild());
    }
  }

  Future<void> _refreshRoleFromCurrentUser() async {
    final users = _users;
    if (users == null) return;
    try {
      final current = await users.fetchCurrentUser();
      if (isClosed) return;
      final role = current.role.trim();
      if (role.isNotEmpty) {
        await _authService.writeRole(role);
      }
    } catch (_) {
      // Keep the locally stored role; a transient profile failure must not
      // block startup or redirect a valid session to login.
    }
  }
}

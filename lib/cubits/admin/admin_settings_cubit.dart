import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/users_repository.dart';
import '../../models/user_summary.dart';

enum AdminSettingsStatus { initial, loggingOut, loggedOut }

enum AdminSettingsProfileStatus { initial, loading, success, failure }

class AdminSettingsState extends Equatable {
  final AdminSettingsStatus status;
  final AdminSettingsProfileStatus profileStatus;
  final UserSummary user;
  final Failure? failure;

  const AdminSettingsState({
    this.status = AdminSettingsStatus.initial,
    this.profileStatus = AdminSettingsProfileStatus.initial,
    this.user = const UserSummary.empty(),
    this.failure,
  });

  AdminSettingsState copyWith({
    AdminSettingsStatus? status,
    AdminSettingsProfileStatus? profileStatus,
    UserSummary? user,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return AdminSettingsState(
      status: status ?? this.status,
      profileStatus: profileStatus ?? this.profileStatus,
      user: user ?? this.user,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, profileStatus, user, failure];
}

/// Account details come from `GET /users/get_current_user`; logout still uses
/// the two storage services so a signed-out session is cleared everywhere.
class AdminSettingsCubit extends Cubit<AdminSettingsState> {
  final AuthService _authService;
  final StorageService _storageService;
  final UsersRepository _users;
  final AuthRepository? _authRepository;

  AdminSettingsCubit({
    required AuthService authService,
    required StorageService storageService,
    required UsersRepository usersRepository,
    AuthRepository? authRepository,
  }) : _authService = authService,
       _storageService = storageService,
       _users = usersRepository,
       _authRepository = authRepository,
       super(const AdminSettingsState());

  Future<void> loadProfile() async {
    final cached = _cachedUser();
    if (cached != null) {
      emit(
        state.copyWith(
          profileStatus: AdminSettingsProfileStatus.loading,
          user: cached,
          clearFailure: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          profileStatus: AdminSettingsProfileStatus.loading,
          clearFailure: true,
        ),
      );
    }

    try {
      final user = await _users.fetchCurrentUser();
      if (isClosed) return;
      final resolved = _resolvedWithCache(user);
      await _cacheUser(resolved);
      if (isClosed) return;
      emit(
        state.copyWith(
          profileStatus: AdminSettingsProfileStatus.success,
          user: resolved,
          clearFailure: true,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      final fallback = state.user.hasId || state.user.displayName.isNotEmpty
          ? state.user
          : _cachedUser();
      emit(
        state.copyWith(
          profileStatus: fallback != null
              ? AdminSettingsProfileStatus.success
              : AdminSettingsProfileStatus.failure,
          user: fallback ?? state.user,
          failure: fallback == null ? error.failure : null,
          clearFailure: fallback != null,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      final fallback = state.user.hasId || state.user.displayName.isNotEmpty
          ? state.user
          : _cachedUser();
      emit(
        state.copyWith(
          profileStatus: fallback != null
              ? AdminSettingsProfileStatus.success
              : AdminSettingsProfileStatus.failure,
          user: fallback ?? state.user,
          failure: fallback == null
              ? const Failure(AppStrings.errorOccurred)
              : null,
          clearFailure: fallback != null,
        ),
      );
    }
  }

  UserSummary? _cachedUser() {
    final name = (_storageService.cachedAdminName ?? '').trim();
    final email = (_storageService.cachedAdminEmail ?? '').trim();
    final dateOfJoin = (_storageService.cachedAdminDateOfJoin ?? '').trim();
    if (name.isEmpty && email.isEmpty && dateOfJoin.isEmpty) return null;
    return UserSummary(
      name: name,
      email: email,
      dateOfJoin: dateOfJoin,
      isActive: true,
    );
  }

  UserSummary _resolvedWithCache(UserSummary user) {
    final cached = _cachedUser();
    final name = user.displayName.trim().isNotEmpty
        ? user.displayName
        : (cached?.displayName ?? '');
    final email = user.email.trim().isNotEmpty
        ? user.email.trim()
        : (cached?.email ?? '');
    final dateOfJoin = user.dateOfJoin.trim().isNotEmpty
        ? user.dateOfJoin
        : (cached?.dateOfJoin ?? '');
    return UserSummary(
      id: user.id,
      name: name,
      firstName: user.firstName.trim().isNotEmpty
          ? user.firstName.trim()
          : cached?.firstName.trim() ?? '',
      lastName: user.lastName.trim().isNotEmpty
          ? user.lastName.trim()
          : cached?.lastName.trim() ?? '',
      email: email,
      role: user.role,
      isActive: user.isActive,
      dateOfJoin: dateOfJoin,
      age: user.age,
      imagePath: user.imagePath,
      circles: user.circles,
    );
  }

  Future<void> _cacheUser(UserSummary user) async {
    final name = user.displayName.trim();
    final email = user.email.trim();
    final dateOfJoin = user.dateOfJoin.trim();
    if (name.isNotEmpty) await _storageService.setCachedAdminName(name);
    if (email.isNotEmpty) await _storageService.setCachedAdminEmail(email);
    if (dateOfJoin.isNotEmpty) {
      await _storageService.setCachedAdminDateOfJoin(dateOfJoin);
    }
  }

  Future<void> logout() async {
    emit(state.copyWith(status: AdminSettingsStatus.loggingOut));
    try {
      if (_authRepository != null) {
        await _authRepository.logout();
      } else {
        await _authService.clearSession();
      }
    } catch (_) {
      await _authService.clearSession();
    } finally {
      await _storageService.clearSession();
    }
    if (isClosed) return;
    emit(state.copyWith(status: AdminSettingsStatus.loggedOut));
  }
}

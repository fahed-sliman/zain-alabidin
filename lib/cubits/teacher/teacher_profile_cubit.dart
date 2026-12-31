import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/teacher/teacher_profile.dart';

enum TeacherProfileStatus { initial, loading, loaded, failure, loggingOut, loggedOut }

class TeacherProfileState extends Equatable {
  final TeacherProfileStatus status;
  final TeacherProfile? profile;
  final String? errorMessage;

  const TeacherProfileState({
    this.status = TeacherProfileStatus.initial,
    this.profile,
    this.errorMessage,
  });

  bool get isLoggingOut => status == TeacherProfileStatus.loggingOut;

  TeacherProfileState copyWith({
    TeacherProfileStatus? status,
    TeacherProfile? profile,
    String? errorMessage,
  }) {
    return TeacherProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, profile, errorMessage];
}

class TeacherProfileCubit extends Cubit<TeacherProfileState> {
  final TeacherRepository _repository;
  final AuthService _authService;
  final StorageService _storageService;
  final AuthRepository? _authRepository;

  TeacherProfileCubit({
    required TeacherRepository repository,
    required AuthService authService,
    required StorageService storageService,
    AuthRepository? authRepository,
  }) : _repository = repository,
       _authService = authService,
       _storageService = storageService,
       _authRepository = authRepository,
       super(const TeacherProfileState());

  Future<void> load() async {
    final cachedName = _storageService.cachedTeacherName ?? '';
    final cachedEmail = _storageService.cachedTeacherEmail ?? '';
    final cachedDate = _storageService.cachedTeacherDateOfJoin ?? '';
    if (cachedName.isNotEmpty || cachedEmail.isNotEmpty || cachedDate.isNotEmpty) {
      emit(state.copyWith(
        status: TeacherProfileStatus.loading,
        profile: TeacherProfile(id: '', name: cachedName, email: cachedEmail, dateOfJoin: cachedDate),
      ));
    } else {
      emit(state.copyWith(status: TeacherProfileStatus.loading));
    }
    try {
      final profile = await _repository.fetchProfile();
      if (isClosed) return;
      // Keep full cached name if API returns an empty/partial unexpected value.
      var resolvedName = profile.name.trim();
      final cached = cachedName.trim();
      if (resolvedName.isEmpty || (cached.contains(' ') && !resolvedName.contains(' '))) {
        resolvedName = cached;
      }
      final resolvedEmail = profile.email.trim().isNotEmpty ? profile.email.trim() : cachedEmail;
      final resolvedDate = profile.dateOfJoin.trim().isNotEmpty ? profile.dateOfJoin.trim() : cachedDate;
      final resolved = TeacherProfile(
        id: profile.id,
        name: resolvedName,
        email: resolvedEmail,
        dateOfJoin: resolvedDate,
      );
      if (resolvedName.isNotEmpty) await _storageService.setCachedTeacherName(resolvedName);
      if (isClosed) return;
      if (resolvedEmail.isNotEmpty) await _storageService.setCachedTeacherEmail(resolvedEmail);
      if (isClosed) return;
      if (resolvedDate.isNotEmpty) await _storageService.setCachedTeacherDateOfJoin(resolvedDate);
      if (isClosed) return;
      emit(state.copyWith(status: TeacherProfileStatus.loaded, profile: resolved));
    } catch (e) {
      if (isClosed) return;
      final hasCached = (state.profile?.name ?? '').trim().isNotEmpty ||
          (state.profile?.email ?? '').trim().isNotEmpty;
      emit(state.copyWith(
        status: hasCached ? TeacherProfileStatus.loaded : TeacherProfileStatus.failure,
        errorMessage: e is AppException
            ? e.failure.message
            : AppStrings.errorOccurred,
      ));
    }
  }

  Future<void> logout() async {
    emit(state.copyWith(status: TeacherProfileStatus.loggingOut));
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
      if (!isClosed) emit(state.copyWith(status: TeacherProfileStatus.loggedOut));
    }
  }
}

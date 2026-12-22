import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/teacher/teacher_profile.dart';

enum TeacherProfileStatus { initial, loading, loaded, failure, loggedOut }

class TeacherProfileState extends Equatable {
  final TeacherProfileStatus status;
  final TeacherProfile? profile;
  final String? errorMessage;

  const TeacherProfileState({
    this.status = TeacherProfileStatus.initial,
    this.profile,
    this.errorMessage,
  });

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

  TeacherProfileCubit({
    required TeacherRepository repository,
    required AuthService authService,
    required StorageService storageService,
  }) : _repository = repository,
       _authService = authService,
       _storageService = storageService,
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
      if (resolvedEmail.isNotEmpty) await _storageService.setCachedTeacherEmail(resolvedEmail);
      if (resolvedDate.isNotEmpty) await _storageService.setCachedTeacherDateOfJoin(resolvedDate);
      emit(state.copyWith(status: TeacherProfileStatus.loaded, profile: resolved));
    } catch (e) {
      if (isClosed) return;
      final hasCached = (state.profile?.name ?? '').trim().isNotEmpty ||
          (state.profile?.email ?? '').trim().isNotEmpty;
      emit(state.copyWith(
        status: hasCached ? TeacherProfileStatus.loaded : TeacherProfileStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> logout() async {
    await _authService.clearSession();
    await _storageService.clearSession();
    if (isClosed) return;
    emit(state.copyWith(status: TeacherProfileStatus.loggedOut));
  }
}

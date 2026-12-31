import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/repositories/teacher/teacher_repository.dart';
import '../../../models/teacher/teacher_halaqah.dart';
import '../../../models/teacher/teacher_profile.dart';

enum TeacherHomeStatus { initial, loading, loaded, failure }

class TeacherHomeState extends Equatable {
  final TeacherHomeStatus status;
  final TeacherHalaqahType selectedType;
  final TeacherProfile? profile;
  final List<TeacherHalaqah> halaqat;
  final String? errorMessage;

  const TeacherHomeState({
    this.status = TeacherHomeStatus.initial,
    this.selectedType = TeacherHalaqahType.quran,
    this.profile,
    this.halaqat = const [],
    this.errorMessage,
  });

  List<TeacherHalaqah> get filteredHalaqat =>
      halaqat.where((h) => h.type == selectedType).toList();

  TeacherHomeState copyWith({
    TeacherHomeStatus? status,
    TeacherHalaqahType? selectedType,
    TeacherProfile? profile,
    List<TeacherHalaqah>? halaqat,
    String? errorMessage,
  }) {
    return TeacherHomeState(
      status: status ?? this.status,
      selectedType: selectedType ?? this.selectedType,
      profile: profile ?? this.profile,
      halaqat: halaqat ?? this.halaqat,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    selectedType,
    profile,
    halaqat,
    errorMessage,
  ];
}

class TeacherHomeCubit extends Cubit<TeacherHomeState> {
  final TeacherRepository _repository;
  final StorageService _storageService;

  TeacherHomeCubit({
    required TeacherRepository repository,
    required StorageService storageService,
  })  : _repository = repository,
        _storageService = storageService,
        super(const TeacherHomeState());

  Future<void> load() async {
    final cachedName = _storageService.cachedTeacherName ?? '';
    final cachedEmail = _storageService.cachedTeacherEmail ?? '';
    final cachedDate = _storageService.cachedTeacherDateOfJoin ?? '';
    final cachedProfile = (cachedName.isNotEmpty || cachedEmail.isNotEmpty || cachedDate.isNotEmpty)
        ? TeacherProfile(id: '', name: cachedName, email: cachedEmail, dateOfJoin: cachedDate)
        : null;
    emit(state.copyWith(status: TeacherHomeStatus.loading, profile: cachedProfile ?? state.profile));
    try {
      final profile = await _repository.fetchProfile();
      if (isClosed) return;
      var resolvedName = profile.name.trim();
      final cached = cachedName.trim();
      if (resolvedName.isEmpty || (cached.contains(' ') && !resolvedName.contains(' '))) {
        resolvedName = cached;
      }
      final resolvedEmail = profile.email.trim().isNotEmpty ? profile.email.trim() : cachedEmail;
      final resolvedDate = profile.dateOfJoin.trim().isNotEmpty ? profile.dateOfJoin.trim() : cachedDate;
      final resolved = TeacherProfile(id: profile.id, name: resolvedName, email: resolvedEmail, dateOfJoin: resolvedDate);
      if (resolvedName.isNotEmpty) await _storageService.setCachedTeacherName(resolvedName);
      if (isClosed) return;
      if (resolvedEmail.isNotEmpty) await _storageService.setCachedTeacherEmail(resolvedEmail);
      if (isClosed) return;
      if (resolvedDate.isNotEmpty) await _storageService.setCachedTeacherDateOfJoin(resolvedDate);
      if (isClosed) return;
      final halaqat = await _repository.fetchHalaqat();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeacherHomeStatus.loaded,
          profile: resolved,
          halaqat: halaqat,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      // Keep cached profile/previous data visible on failure.
      emit(
        state.copyWith(
          status: state.halaqat.isNotEmpty ? TeacherHomeStatus.loaded : TeacherHomeStatus.failure,
          errorMessage: e is AppException
              ? e.failure.message
              : AppStrings.errorOccurred,
          profile: state.profile ?? cachedProfile,
        ),
      );
    }
  }

  void selectType(TeacherHalaqahType type) {
    if (type != state.selectedType) {
      emit(state.copyWith(selectedType: type));
    }
  }
}

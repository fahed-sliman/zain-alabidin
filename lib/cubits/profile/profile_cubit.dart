import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/student_repository.dart';
import '../../models/parent_model.dart';
import '../../models/student_model.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final StudentRepository _studentRepository;
  final StorageService? _storageService;
  final AuthService? _authService;
  final AuthRepository? _authRepository;

  ProfileCubit({
    required StudentRepository studentRepository,
    StorageService? storageService,
    AuthService? authService,
    AuthRepository? authRepository,
  }) : _studentRepository = studentRepository,
       _storageService = storageService,
       _authService = authService,
       _authRepository = authRepository,
       super(const ProfileState()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    emit(state.copyWith(status: ProfileStatus.loading, clearFailure: true));

    try {
      final (:account, :students) = await _studentRepository.fetchProfile();
      if (isClosed) return;
      final selected = _resolveSelectedChild(students);

      final cachedEmail = _storageService?.cachedParentEmail ?? '';
      final cachedParentName = _storageService?.cachedParentName ?? '';
      final parent = ParentModel(
        name: account.name.trim().isNotEmpty ? account.name : cachedParentName,
        email: account.email.trim().isNotEmpty ? account.email : cachedEmail,
        dateOfJoin: account.dateOfJoin,
      );
      if (parent.email.trim().isNotEmpty) {
        await _storageService?.setCachedParentEmail(parent.email);
        if (isClosed) return;
      }
      if (parent.name.trim().isNotEmpty) {
        await _storageService?.setCachedParentName(parent.name);
        if (isClosed) return;
      }
      if (selected != null && selected.displayName.trim().isNotEmpty) {
        await _storageService?.setCachedStudentName(selected.displayName);
        await _authService?.writeStudentName(selected.displayName);
        if (isClosed) return;
      }

      emit(
        state.copyWith(
          status: ProfileStatus.success,
          parent: parent,
          children: students,
          selectedChild: selected,
          clearFailure: true,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      final cachedEmail = _storageService?.cachedParentEmail ?? '';
      final cachedParentName = _storageService?.cachedParentName ?? '';
      if (cachedEmail.isNotEmpty || cachedParentName.isNotEmpty) {
        emit(
          state.copyWith(
            status: ProfileStatus.success,
            parent: ParentModel(
              name: cachedParentName,
              email: cachedEmail,
              dateOfJoin: state.parent.dateOfJoin,
            ),
            clearFailure: true,
          ),
        );
        return;
      }
      emit(
        state.copyWith(status: ProfileStatus.failure, failure: error.failure),
      );
    } catch (_) {
      if (isClosed) return;
      final cachedEmail = _storageService?.cachedParentEmail ?? '';
      final cachedParentName = _storageService?.cachedParentName ?? '';
      if (cachedEmail.isNotEmpty || cachedParentName.isNotEmpty) {
        emit(
          state.copyWith(
            status: ProfileStatus.success,
            parent: ParentModel(
              name: cachedParentName,
              email: cachedEmail,
              dateOfJoin: state.parent.dateOfJoin,
            ),
            clearFailure: true,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  StudentModel? _resolveSelectedChild(List<StudentModel> students) {
    final storedId = _storageService?.selectedChildId;
    if (storedId == null || storedId.isEmpty) {
      return students.isEmpty ? null : students.first;
    }
    for (final student in students) {
      if (student.id == storedId) return student;
    }
    return students.isEmpty ? null : students.first;
  }

  Future<void> switchChild(StudentModel child) async {
    await _storageService?.setSelectedChildId(child.id);
    await _authService?.writeStudentId(child.id);
    await _authService?.writeStudentName(child.displayName);
    await _storageService?.setCachedStudentName(child.displayName);
    if (isClosed) return;

    emit(
      state.copyWith(status: ProfileStatus.childChanged, selectedChild: child),
    );
  }

  Future<void> logout() async {
    emit(state.copyWith(status: ProfileStatus.loggingOut, clearFailure: true));
    try {
      // Best-effort server logout (clears FCM token).
      if (_authRepository != null) {
        await _authRepository.logout();
      } else {
        await _authService?.clearSession();
      }
    } catch (_) {
      await _authService?.clearSession();
    } finally {
      // Always clear cached names/selected child, even after a successful
      // repository logout (which only clears the secure token store).
      await _storageService?.clearSession();
    }
    if (isClosed) return;
    emit(const ProfileState(status: ProfileStatus.loggedOut));
  }
}

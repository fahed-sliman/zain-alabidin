import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/student_repository.dart';
import '../../models/student_model.dart';
import 'select_child_state.dart';

class SelectChildCubit extends Cubit<SelectChildState> {
  final StudentRepository _studentRepository;
  final StorageService? _storageService;
  final AuthService? _authService;

  SelectChildCubit({
    required StudentRepository studentRepository,
    StorageService? storageService,
    AuthService? authService,
  }) : _studentRepository = studentRepository,
       _storageService = storageService,
       _authService = authService,
       super(const SelectChildState()) {
    loadChildren();
  }

  Future<void> loadChildren() async {
    if (isClosed) return;
    emit(state.copyWith(status: SelectChildStatus.loading, clearFailure: true));

    try {
      final children = await _studentRepository.fetchStudents();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: children.isEmpty
              ? SelectChildStatus.empty
              : SelectChildStatus.success,
          children: children,
          clearFailure: true,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SelectChildStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SelectChildStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  Future<void> selectChild(StudentModel child) async {
    await _storageService?.setSelectedChildId(child.id);
    await _authService?.writeStudentId(child.id);
    await _authService?.writeStudentName(child.displayName);

    if (isClosed) return;
    emit(
      state.copyWith(status: SelectChildStatus.selected, selectedChild: child),
    );
  }
}

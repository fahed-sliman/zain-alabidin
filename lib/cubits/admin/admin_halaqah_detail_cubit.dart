import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';
import '../../data/repositories/admin/admin_read_repository.dart';
import '../../models/admin/admin_halaqah.dart';

enum AdminHalaqahDetailStatus { initial, loading, success, failure }

class AdminHalaqahDetailState extends Equatable {
  final AdminHalaqahDetailStatus status;
  final AdminHalaqah? halaqah;
  final Failure? failure;

  const AdminHalaqahDetailState({
    this.status = AdminHalaqahDetailStatus.initial,
    this.halaqah,
    this.failure,
  });

  AdminHalaqahDetailState copyWith({
    AdminHalaqahDetailStatus? status,
    AdminHalaqah? halaqah,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return AdminHalaqahDetailState(
      status: status ?? this.status,
      halaqah: halaqah ?? this.halaqah,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, halaqah, failure];
}

/// Loads `GET /quran-circles/management/{id}` for the halaqah detail screen.
class AdminHalaqahDetailCubit extends Cubit<AdminHalaqahDetailState> {
  AdminHalaqahDetailCubit({
    required AdminReadRepository repository,
    required this.id,
  }) : _repository = repository,
       super(const AdminHalaqahDetailState());

  final AdminReadRepository _repository;
  final String id;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: AdminHalaqahDetailStatus.loading,
        clearFailure: true,
      ),
    );
    try {
      final halaqah = await _repository.fetchHalaqahManagement(id);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminHalaqahDetailStatus.success,
          halaqah: halaqah,
          clearFailure: true,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminHalaqahDetailStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminHalaqahDetailStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';

enum AdminDataStatus { initial, loading, success, failure }

class AdminDataState<T> extends Equatable {
  final AdminDataStatus status;
  final List<T> items;
  final Failure? failure;

  const AdminDataState({
    this.status = AdminDataStatus.initial,
    this.items = const [],
    this.failure,
  });

  AdminDataState<T> copyWith({
    AdminDataStatus? status,
    List<T>? items,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return AdminDataState<T>(
      status: status ?? this.status,
      items: items ?? this.items,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, items, failure];
}

/// Generic read-only cubit used by admin detail screens.
class AdminDataCubit<T> extends Cubit<AdminDataState<T>> {
  final Future<List<T>> Function() _fetch;

  AdminDataCubit({required Future<List<T>> Function() fetch})
    : _fetch = fetch,
      super(AdminDataState<T>());

  Future<void> load() async {
    emit(state.copyWith(status: AdminDataStatus.loading, clearFailure: true));
    try {
      final items = await _fetch();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminDataStatus.success,
          items: items,
          clearFailure: true,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminDataStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminDataStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }
}

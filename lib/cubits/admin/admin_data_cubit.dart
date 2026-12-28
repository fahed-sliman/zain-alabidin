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

  bool get hasData => items.isNotEmpty || status == AdminDataStatus.success;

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
  final Future<List<T>?> Function()? _readCache;
  final Future<void> Function(List<T> items)? _writeCache;

  AdminDataCubit({
    required Future<List<T>> Function() fetch,
    Future<List<T>?> Function()? readCache,
    Future<void> Function(List<T> items)? writeCache,
  })  : _fetch = fetch,
        _readCache = readCache,
        _writeCache = writeCache,
        super(AdminDataState<T>());

  Future<void> load({bool forceRefresh = false}) async {
    List<T>? cached;
    if (!forceRefresh && _readCache != null) {
      try {
        cached = await _readCache();
      } catch (_) {
        cached = null;
      }
    }
    if (cached != null && cached.isNotEmpty) {
      emit(
        state.copyWith(
          status: AdminDataStatus.success,
          items: cached,
          clearFailure: true,
        ),
      );
    } else {
      emit(state.copyWith(status: AdminDataStatus.loading, clearFailure: true));
    }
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
      if (_writeCache != null) {
        try {
          await _writeCache(items);
        } catch (_) {}
      }
    } on AppException catch (error) {
      if (isClosed) return;
      if (state.items.isNotEmpty) return;
      emit(
        state.copyWith(
          status: AdminDataStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      if (state.items.isNotEmpty) return;
      emit(
        state.copyWith(
          status: AdminDataStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }
}

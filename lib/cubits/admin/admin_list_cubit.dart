import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/failure.dart';

enum AdminListStatus { initial, loading, success, failure }

/// Shared list state for the four simple admin tabs (students, teachers,
/// supervisors, announcements).
class AdminListState<T> extends Equatable {
  final AdminListStatus status;
  final List<T> items;
  final String query;
  final Failure? failure;

  const AdminListState({
    this.status = AdminListStatus.initial,
    this.items = const [],
    this.query = '',
    this.failure,
  });

  List<T> filtered(bool Function(T item, String query) matches) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return items;
    return items.where((item) => matches(item, normalized)).toList();
  }

  AdminListState<T> copyWith({
    AdminListStatus? status,
    List<T>? items,
    String? query,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return AdminListState<T>(
      status: status ?? this.status,
      items: items ?? this.items,
      query: query ?? this.query,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, items, query, failure];
}

class AdminListCubit<T> extends Cubit<AdminListState<T>> {
  final Future<List<T>> Function() _fetch;
  final Future<List<T>> Function({String? courseId, String? circleId})?
      _fetchFiltered;
  final bool Function(T item, String query) _matches;
  final Future<List<T>?> Function({String? courseId, String? circleId})? _readCache;
  final Future<void> Function(List<T> items, {String? courseId, String? circleId})? _writeCache;

  AdminListCubit({
    required Future<List<T>> Function() fetch,
    required bool Function(T item, String query) matches,
    Future<List<T>> Function({String? courseId, String? circleId})?
        fetchFiltered,
    Future<List<T>?> Function({String? courseId, String? circleId})? readCache,
    Future<void> Function(List<T> items, {String? courseId, String? circleId})? writeCache,
  }) : _fetch = fetch,
       _fetchFiltered = fetchFiltered,
       _matches = matches,
       _readCache = readCache,
       _writeCache = writeCache,
       super(AdminListState<T>());

  Future<void> fetchItems({String? courseId, String? circleId}) async {
    List<T>? cached;
    if (_readCache != null) {
      try {
        cached = await _readCache(courseId: courseId, circleId: circleId);
      } catch (_) {
        cached = null;
      }
    }
    if (cached != null && cached.isNotEmpty) {
      emit(
        state.copyWith(
          status: AdminListStatus.success,
          items: cached,
          clearFailure: true,
        ),
      );
    } else {
      emit(state.copyWith(status: AdminListStatus.loading, clearFailure: true));
    }

    try {
      final items =
          _fetchFiltered != null && (courseId != null || circleId != null)
              ? await _fetchFiltered(courseId: courseId, circleId: circleId)
              : await _fetch();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminListStatus.success,
          items: items,
          clearFailure: true,
        ),
      );
      if (_writeCache != null) {
        try {
          await _writeCache(items, courseId: courseId, circleId: circleId);
        } catch (_) {}
      }
    } on AppException catch (error) {
      if (isClosed) return;
      if (state.items.isNotEmpty) return;
      emit(
        state.copyWith(
          status: AdminListStatus.failure,
          failure: error.failure,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      if (state.items.isNotEmpty) return;
      emit(
        state.copyWith(
          status: AdminListStatus.failure,
          failure: const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  void search(String query) => emit(state.copyWith(query: query));

  bool matches(T item, String query) => _matches(item, query);
}

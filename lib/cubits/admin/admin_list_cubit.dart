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

typedef AdminListFetcher<T> = Future<List<T>> Function();
typedef AdminListFilteredFetcher<T> = Future<List<T>> Function({
  String? courseId,
  String? circleId,
});
typedef AdminListMatcher<T> = bool Function(T item, String query);

class AdminListCubit<T> extends Cubit<AdminListState<T>> {
  final AdminListFetcher<T> _fetch;
  final AdminListFilteredFetcher<T>? _fetchFiltered;
  final AdminListMatcher<T> _matches;
  String? _courseId;
  String? _circleId;

  AdminListCubit({
    required AdminListFetcher<T> fetch,
    AdminListFilteredFetcher<T>? fetchFiltered,
    required AdminListMatcher<T> matches,
  })  : _fetch = fetch,
        _fetchFiltered = fetchFiltered,
        _matches = matches,
        super(const AdminListState());

  Future<void> fetchItems({String? courseId, String? circleId}) async {
    _courseId = courseId;
    _circleId = circleId;
    emit(state.copyWith(status: AdminListStatus.loading, clearFailure: true));
    try {
      final items = await _load();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminListStatus.success,
          items: items,
          clearFailure: true,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminListStatus.failure,
          failure: error is AppException
              ? error.failure
              : const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  Future<List<T>> _load() {
    final hasFilter = (_courseId?.trim().isNotEmpty ?? false) ||
        (_circleId?.trim().isNotEmpty ?? false);
    if (hasFilter && _fetchFiltered != null) {
      return _fetchFiltered(courseId: _courseId, circleId: _circleId);
    }
    return _fetch();
  }

  void search(String query) => emit(state.copyWith(query: query));

  List<T> get visibleItems => state.filtered(_matches);
}

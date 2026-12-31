import 'dart:async';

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
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  const AdminListState({
    this.status = AdminListStatus.initial,
    this.items = const [],
    this.query = '',
    this.failure,
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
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
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return AdminListState<T>(
      status: status ?? this.status,
      items: items ?? this.items,
      query: query ?? this.query,
      failure: clearFailure ? null : failure ?? this.failure,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    query,
    failure,
    page,
    hasMore,
    isLoadingMore,
  ];
}

typedef AdminListFetcher<T> = Future<List<T>> Function();
typedef AdminListFilteredFetcher<T> = Future<List<T>> Function({
  String? courseId,
  String? circleId,
});

/// Paged + server-side search fetcher. Used when the backend exposes
/// `page`/`limit`/`search` query parameters.
typedef AdminListPagedFetcher<T> = Future<List<T>> Function({
  int? page,
  int? limit,
  String? search,
  String? courseId,
  String? circleId,
});
typedef AdminListMatcher<T> = bool Function(T item, String query);

class AdminListCubit<T> extends Cubit<AdminListState<T>> {
  static const int pageSize = 50;

  final AdminListFetcher<T> _fetch;
  final AdminListFilteredFetcher<T>? _fetchFiltered;
  final AdminListPagedFetcher<T>? _fetchPaged;
  final AdminListMatcher<T> _matches;
  String? _courseId;
  String? _circleId;
  Timer? _searchDebounce;

  AdminListCubit({
    required AdminListFetcher<T> fetch,
    AdminListFilteredFetcher<T>? fetchFiltered,
    AdminListPagedFetcher<T>? fetchPaged,
    required AdminListMatcher<T> matches,
  })  : _fetch = fetch,
        _fetchFiltered = fetchFiltered,
        _fetchPaged = fetchPaged,
        _matches = matches,
        super(AdminListState<T>());

  /// Whether list data is paged/filtered by the backend rather than locally.
  bool get usesServerSearch => _fetchPaged != null;

  Future<void> fetchItems({String? courseId, String? circleId}) async {
    _courseId = courseId;
    _circleId = circleId;
    emit(state.copyWith(status: AdminListStatus.loading, clearFailure: true));
    try {
      final items = await _load(page: 1);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminListStatus.success,
          items: items,
          page: 1,
          hasMore: usesServerSearch && items.length >= pageSize,
          isLoadingMore: false,
          clearFailure: true,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AdminListStatus.failure,
          isLoadingMore: false,
          failure: error is AppException
              ? error.failure
              : const Failure(AppStrings.errorOccurred),
        ),
      );
    }
  }

  /// Loads the next page for paging-enabled lists.
  Future<void> loadMore() async {
    if (!usesServerSearch ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.status != AdminListStatus.success) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    try {
      final nextPage = state.page + 1;
      final items = await _load(page: nextPage);
      if (isClosed) return;
      emit(
        state.copyWith(
          items: [...state.items, ...items],
          page: nextPage,
          hasMore: items.length >= pageSize,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<List<T>> _load({required int page}) {
    if (_fetchPaged != null) {
      final search = state.query.trim();
      return _fetchPaged(
        page: page,
        limit: pageSize,
        search: search.isEmpty ? null : search,
        courseId: _courseId,
        circleId: _circleId,
      );
    }
    final hasFilter = (_courseId?.trim().isNotEmpty ?? false) ||
        (_circleId?.trim().isNotEmpty ?? false);
    if (hasFilter && _fetchFiltered != null) {
      return _fetchFiltered(courseId: _courseId, circleId: _circleId);
    }
    return _fetch();
  }

  void search(String query) {
    emit(state.copyWith(query: query));
    if (!usesServerSearch) return;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (isClosed) return;
      fetchItems(courseId: _courseId, circleId: _circleId);
    });
  }

  List<T> get visibleItems => usesServerSearch ? state.items : state.filtered(_matches);

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}

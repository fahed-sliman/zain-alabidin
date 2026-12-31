import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/admin/admin_list_cubit.dart';
import '../../shared/widgets/app_async_gate.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_load_more.dart';
import '../../shared/widgets/app_screen_scaffold.dart';
import 'widgets/admin_search_field.dart';
import 'widgets/admin_settings_action.dart';
import '../../shared/widgets/app_snackbar.dart';

/// Shared shell for the four simple admin tabs.
class AdminListScreen<T> extends StatefulWidget {
  final String title;
  final String searchHint;
  final String emptyMessage;
  final IconData emptyIcon;
  final bool Function(T item, String query) matches;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final VoidCallback? onAdd;

  const AdminListScreen({
    super.key,
    required this.title,
    required this.searchHint,
    required this.emptyMessage,
    required this.emptyIcon,
    required this.matches,
    required this.itemBuilder,
    this.onAdd,
  });

  @override
  State<AdminListScreen<T>> createState() => _AdminListScreenState<T>();
}

class _AdminListScreenState<T> extends State<AdminListScreen<T>> {
  @override
  void initState() {
    super.initState();
    context.read<AdminListCubit<T>>().fetchItems();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fabAccent = isDark ? AppColors.primaryLight : AppColors.primary;

    return AppScreenScaffold(
      title: widget.title,
      actions: const [AdminSettingsAction()],
      resizeToAvoidBottomInset: false,
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark ? AppColors.darkCardBackground : Colors.white,
        foregroundColor: fabAccent,
        elevation: 3,
        shape: CircleBorder(
          side: BorderSide(color: fabAccent, width: 2),
        ),
        onPressed:
            widget.onAdd ??
            () {
              AppSnackbar.showError(context, AppStrings.adminComingSoon);
            },
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: BlocBuilder<AdminListCubit<T>, AdminListState<T>>(
        builder: (context, state) {
          final isLoading = (state.status == AdminListStatus.loading ||
                  state.status == AdminListStatus.initial) &&
              state.items.isEmpty;
          final hasData = state.items.isNotEmpty || state.status == AdminListStatus.success;
          return AppAsyncGate(
            isLoading: isLoading,
            hasData: hasData,
            errorMessage: state.status == AdminListStatus.failure
                ? (state.failure?.message ?? AppStrings.errorOccurred)
                : null,
            onRetry: () => context.read<AdminListCubit<T>>().fetchItems(),
            child: Builder(
              builder: (context) {
                final cubit = context.read<AdminListCubit<T>>();
                final items = cubit.visibleItems;
                final isEmpty = items.isEmpty;
                return Column(
                  children: [
                    AdminSearchField(
                      hint: widget.searchHint,
                      onChanged: (query) {
                        context.read<AdminListCubit<T>>().search(query);
                      },
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () => context.read<AdminListCubit<T>>().fetchItems(),
                        child: isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                children: [
                                  SizedBox(
                                    height: 320,
                                    child: AppEmptyState(
                                      message: state.query.trim().isEmpty
                                          ? widget.emptyMessage
                                          : AppStrings.adminNoResults,
                                      icon: state.query.trim().isEmpty
                                          ? widget.emptyIcon
                                          : Icons.search_off_rounded,
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  AppDimensions.p16,
                                  AppDimensions.p4,
                                  AppDimensions.p16,
                                  AppDimensions.p48,
                                ),
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                itemCount: items.length + 1,
                                itemBuilder: (context, index) {
                                  if (index == items.length) {
                                    return AppLoadMore(
                                      hasMore: state.hasMore,
                                      isLoading: state.isLoadingMore,
                                      onPressed: () => cubit.loadMore(),
                                    );
                                  }
                                  return widget.itemBuilder(context, items[index]);
                                },
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

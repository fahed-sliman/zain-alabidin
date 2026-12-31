import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/injection.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/notes/notes_cubit.dart';
import '../../cubits/notes/notes_state.dart';
import '../../data/repositories/notes_repository.dart';
import '../shared/widgets/app_empty_state.dart';
import '../shared/widgets/app_error_state.dart';
import '../shared/widgets/app_load_more.dart';
import '../shared/widgets/app_loading.dart';
import '../shared/widgets/app_screen_scaffold.dart';
import 'widgets/note_card.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          NotesCubit(notesRepository: getIt<NotesRepository>())..fetchNotes(),
      child: AppScreenScaffold(
        title: AppStrings.notesTitle,
        onBack: () => Navigator.pop(context),
        body: BlocBuilder<NotesCubit, NotesState>(
          builder: (context, state) {
            if (state.status == NotesStatus.loading ||
                state.status == NotesStatus.initial) {
              return const AppLoading();
            }

            if (state.status == NotesStatus.failure) {
              return AppErrorState(
                message: state.failure?.message ?? AppStrings.errorOccurred,
                onRetry: () => context.read<NotesCubit>().fetchNotes(),
              );
            }

            if (state.notes.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => context.read<NotesCubit>().fetchNotes(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  children: const [
                    SizedBox(height: 320),
                    AppEmptyState(
                      message: AppStrings.noNotes,
                      icon: Icons.edit_note_outlined,
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => context.read<NotesCubit>().fetchNotes(),
              child: ListView.builder(
                padding: const EdgeInsets.all(AppDimensions.p16),
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                itemCount: state.notes.length + 1,
                itemBuilder: (context, index) {
                  if (index == state.notes.length) {
                    return AppLoadMore(
                      hasMore: state.hasMore,
                      isLoading: state.isLoadingMore,
                      onPressed: () => context.read<NotesCubit>().loadMore(),
                    );
                  }
                  return NoteCard(note: state.notes[index]);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

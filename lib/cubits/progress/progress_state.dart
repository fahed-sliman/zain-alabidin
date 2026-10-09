import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/surah_progress.dart';

enum ProgressStatus { initial, loading, success, failure }

class ProgressState extends Equatable {
  final ProgressStatus status;
  final List<SurahProgress> surahs;
  final Failure? failure;

  const ProgressState({
    this.status = ProgressStatus.initial,
    this.surahs = const [],
    this.failure,
  });

  ProgressState copyWith({
    ProgressStatus? status,
    List<SurahProgress>? surahs,
    Failure? failure,
  }) {
    return ProgressState(
      status: status ?? this.status,
      surahs: surahs ?? this.surahs,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, surahs, failure];
}

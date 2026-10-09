import 'package:equatable/equatable.dart';

import '../../core/errors/failure.dart';
import '../../models/recitation_model.dart';

enum RecitationStatus { initial, loading, success, failure }

class RecitationState extends Equatable {
  final RecitationStatus status;
  final RecitationPageData data;

  /// Client-side name filter (D14). `null` means "all surahs".
  final String? selectedCourse;
  final String? selectedDate;
  final Failure? failure;

  const RecitationState({
    this.status = RecitationStatus.initial,
    this.data = const RecitationPageData.empty(),
    this.selectedCourse,
    this.selectedDate,
    this.failure,
  });

  /// Records after the client-side name filter is applied.
  List<RecitationRecord> get records {
    if (selectedCourse == null) return data.records;
    return data.records
        .where((record) => record.surahName == selectedCourse)
        .toList();
  }

  List<String> get surahNames => data.surahNames;

  RecitationState copyWith({
    RecitationStatus? status,
    RecitationPageData? data,
    String? selectedCourse,
    String? selectedDate,
    Failure? failure,
    bool clearCourse = false,
    bool clearDate = false,
  }) {
    return RecitationState(
      status: status ?? this.status,
      data: data ?? this.data,
      selectedCourse: clearCourse
          ? null
          : selectedCourse ?? this.selectedCourse,
      selectedDate: clearDate ? null : selectedDate ?? this.selectedDate,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    data,
    selectedCourse,
    selectedDate,
    failure,
  ];
}

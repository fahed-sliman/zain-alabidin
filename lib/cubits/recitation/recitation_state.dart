import 'package:equatable/equatable.dart';
import '../../models/recitation_model.dart';

enum RecitationStatus { initial, loading, success, failure }

class RecitationState extends Equatable {
  final RecitationStatus status;
  final RecitationPageData? data;
  final String? selectedCourse;
  final String? selectedDate;
  final String? errorMessage;

  const RecitationState({
    this.status = RecitationStatus.initial,
    this.data,
    this.selectedCourse,
    this.selectedDate,
    this.errorMessage,
  });

  RecitationState copyWith({
    RecitationStatus? status,
    RecitationPageData? data,
    String? selectedCourse,
    String? selectedDate,
    String? errorMessage,
  }) {
    return RecitationState(
      status: status ?? this.status,
      data: data ?? this.data,
      selectedCourse: selectedCourse ?? this.selectedCourse,
      selectedDate: selectedDate ?? this.selectedDate,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, data, selectedCourse, selectedDate, errorMessage];
}
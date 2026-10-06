import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/recitation_model.dart';
import 'recitation_state.dart';

class RecitationCubit extends Cubit<RecitationState> {
  RecitationCubit() : super(const RecitationState());

  Future<void> fetchRecitationData() async {
    emit(state.copyWith(status: RecitationStatus.loading));

    await Future.delayed(const Duration(milliseconds: 400));

    // Mock Data Matching UI
    const mockData = RecitationPageData(
      summary: RecitationSummary(
        totalAyahs: 480,
        totalPages: 24,
        totalSurahs: 3,
      ),
      records: [
        RecitationRecord(
          id: '1',
          surahName: 'سورة البقرة',
          date: '17/9/2026',
          ayatsRange: 'من الآية 1 إلى الآية 10 (10 آيات)',
          rating: '10/9',
          teacherNote: 'قراءة ممتازة مع مراعاة الغنة وأحكام النون الساكنة والتنوين.',
        ),
        RecitationRecord(
          id: '2',
          surahName: 'سورة الفاتحة',
          date: '15/9/2026',
          ayatsRange: 'من الآية 1 إلى الآية 7 (7 آيات)',
          rating: '10/4',
          teacherNote: null,
        ),
      ],
    );

    emit(state.copyWith(
      status: RecitationStatus.success,
      data: mockData,
    ));
  }

  void filterByCourse(String? course) {
    emit(state.copyWith(selectedCourse: course));
    fetchRecitationData();
  }

  void filterByDate(String? date) {
    emit(state.copyWith(selectedDate: date));
    fetchRecitationData();
  }
}
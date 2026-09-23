import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/course_details_model.dart';
import 'courses_state.dart';

class CoursesCubit extends Cubit<CoursesState> {
  CoursesCubit() : super(const CoursesState());

  Future<void> fetchCourses() async {
    emit(state.copyWith(status: CoursesStatus.loading));

    await Future.delayed(const Duration(milliseconds: 300));

    final mockCourses = const [
      // Quran Tab Courses
      CourseDetailsModel(
        id: '1',
        title: 'الدورة الشتوية لسنة 2026 - 2027',
        description: 'دورة القرآن الكريم الشتوية لسنة 2026 - 2027 لطلاب الابتدائي والإعدادي',
        schedule: 'الأحد - الثلاثاء - الخميس',
        status: 'نشط',
        isRegistered: true,
        category: 'quran',
      ),
      CourseDetailsModel(
        id: '2',
        title: 'الدورة الشتوية لسنة 2025 - 2026',
        description: 'دورة القرآن الكريم الشتوية لسنة 2026 - 2027 لطلاب الابتدائي والإعدادي',
        schedule: 'كل سبت',
        status: 'دورة سابقة',
        isRegistered: false,
        category: 'quran',
      ),
      // Scientific Tab Courses
      CourseDetailsModel(
        id: '3',
        title: 'دورة الفقه الإسلامي',
        description: 'دورة الفقه الإسلامي على المذهب الشافعي لصيف 2026 لطلاب الثانوي',
        schedule: 'السبت - الاثنين - الأربعاء',
        status: 'نشط',
        isRegistered: false,
        category: 'scientific',
      ),
      CourseDetailsModel(
        id: '4',
        title: 'دورة الحديث النبوي',
        description: 'دورة الحديث النبوي والتي يدرس فيها الطالب كتاب رياض الصالحين لطلاب الإعدادي والثانوي',
        schedule: 'كل سبت',
        status: 'دورة سابقة',
        isRegistered: true,
        category: 'scientific',
      ),
    ];

    emit(state.copyWith(
      status: CoursesStatus.success,
      allCourses: mockCourses,
    ));
  }

  void changeTab(CourseTab tab) {
    emit(state.copyWith(selectedTab: tab));
  }
}
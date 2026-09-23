import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/child_model.dart';
import '../../models/dashboard_model.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeState());

  Future<void> loadDashboardData(ChildModel child) async {
    emit(state.copyWith(
      status: HomeStatus.loading,
      selectedChild: child,
    ));

    // Simulate API request using child.id
    await Future.delayed(const Duration(milliseconds: 400));

    final mockData = DashboardData(
      childName: child.name,
      avatarPath: child.avatarPath,
      recentRecitation: const RecitationTask(
        title: 'التسميع الأخير',
        ayatsRange: 'من الآية 21 إلى الآية 45',
        surahName: 'سورة البقرة',
      ),
      currentHomework: const RecitationTask(
        title: 'الوظيفة',
        ayatsRange: 'من الآية 41 إلى الآية 60',
        surahName: 'سورة البقرة',
      ),
      activeCourses: const [
        CourseModel(
          id: '1',
          title: 'دورة تسميع القرآن الكريم',
          teacherName: 'الشيخ: أحمد ديب',
          schedule: 'الأحد - الثلاثاء - الخميس',
          status: 'نشط',
        ),
        CourseModel(
          id: '2',
          title: 'دورة معاني القرآن',
          teacherName: 'الشيخ: محمود علي',
          schedule: 'الأربعاء',
          status: 'نشط',
        ),
      ],
      recentAnnouncements: const [
        AnnouncementModel(
          id: '1',
          title: 'انطلاق مسابقة الحفظ السنوية',
          description: 'يسر إدارة المسجد الإعلان عن بدء التسجيل في المسابقة...',
        ),
      ],
    );

    emit(state.copyWith(
      status: HomeStatus.success,
      data: mockData,
    ));
  }
}
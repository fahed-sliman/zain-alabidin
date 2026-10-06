import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_assets.dart';
import '../../models/dashboard_model.dart';
import 'announcements_state.dart';

class AnnouncementsCubit extends Cubit<AnnouncementsState> {
  AnnouncementsCubit() : super(const AnnouncementsState());

  Future<void> fetchAnnouncements() async {
    emit(state.copyWith(status: AnnouncementsStatus.loading));

    try {
      // Simulate API request
      await Future.delayed(const Duration(milliseconds: 400));

      final images = AppAssets.announcementImages;

      String imageAt(int index) =>
          index < images.length ? images[index] : AppAssets.mosqueLogo;

      final mockAnnouncements = [
        AnnouncementModel(
          id: '1',
          title: 'انطلاق مسابقة الحفظ السنوية',
          description:
              'يسر إدارة المسجد الإعلان عن بدء التسجيل في مسابقة الحفظ السنوية لجميع الطلاب المسجلين في الحلقات، وتستمر التسجيلات حتى نهاية الشهر الجاري.\n\nوتشمل المسابقة ثلاث فئات حسب المستوى الدراسي، مع جوائز تكريم للمتميزين في الحفظ والتلاوة. على أولياء الأمور مراجعة إدارة المسجد للتسجيل.',
          date: '17/9/2026',
          category: 'مسابقات',
          imagePath: imageAt(0),
          isPinned: true,
        ),
        AnnouncementModel(
          id: '2',
          title: 'تعديل موعد حلقة المساء',
          description:
              'ستقام حلقة المساء هذا الأسبوع يوم الخميس بدلاً من الأربعاء بسبب تكليف أحد المعلمين بمهمة خارج المسجد.\n\nيرجى من الطلاب الحضور في الموعد الجديد، مع اعتذار إدارة المسجد عن أي إزعاج.',
          date: '15/9/2026',
          category: 'جداول',
          imagePath: imageAt(1),
        ),
        AnnouncementModel(
          id: '3',
          title: 'تعميم أولياء الأمور',
          description:
              'نرجو من أولياء الأمور مراجعة كشوف الحضور الشهرية والتوقيع عليها قبل نهاية الأسبوع، وتسليمها إلى مشرف الحلقة مباشرة.',
          date: '12/9/2026',
          category: 'عام',
          imagePath: imageAt(2),
        ),
        AnnouncementModel(
          id: '4',
          title: 'دورة فنية في أحكام التجويد',
          description:
              'يفتح المسجد باب التسجيل في الدورة الفنية في أحكام التجويد للطلاب المتميزين، وتبدأ الدورة الشهر القادم بإشراف نخبة من المعلمين.\n\nالدورة مجانية بالكامل، وتخص الطلاب المسجلين في حلقات المسجد.',
          date: '10/9/2026',
          category: 'دورات',
          imagePath: imageAt(3),
        ),
        AnnouncementModel(
          id: '5',
          title: 'استقبال طلبات التسجيل في الحلقات الجديدة',
          description:
              'فتح المسجد باب التسجيل في حلقات جديدة في القرآن الكريم والتفسير، وتُقبل الطلبات عبر إدارة المسجد خلال أوقات الدوام الرسمية.',
          date: '8/9/2026',
          category: 'دورات',
          imagePath: imageAt(4),
        ),
      ];

      emit(state.copyWith(
        status: AnnouncementsStatus.success,
        announcements: mockAnnouncements,
      ));
    } catch (e) {
      emit(state.copyWith(status: AnnouncementsStatus.failure));
    }
  }

  void filterByCategory(String? category) {
    emit(AnnouncementsState(
      status: state.status,
      announcements: state.announcements,
      selectedCategory: category,
    ));
  }
}

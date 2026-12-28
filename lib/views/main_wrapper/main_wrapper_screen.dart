import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/navigation/navigation_cubit.dart';
import '../announcements/announcements_screen.dart';
import '../attendance/attendance_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../recitation/recitation_screen.dart';
import '../shared/widgets/app_close_app_dialog.dart';
import '../shared/widgets/custom_bottom_navigation.dart';

class MainWrapperScreen extends StatelessWidget {
  const MainWrapperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, int>(
      builder: (context, currentIndex) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            if (currentIndex != 0) {
              context.read<NavigationCubit>().changeTab(0);
              return;
            }
            await showCloseAppConfirmDialog(context);
          },
          child: Scaffold(
            bottomNavigationBar: CustomBottomNavigation(
              currentIndex: currentIndex,
              onTap: (index) {
                context.read<NavigationCubit>().changeTab(index);
              },
            ),
            body: IndexedStack(
              index: currentIndex,
              children: const [
                HomeScreen(), // Index 0: الرئيسية
                RecitationScreen(), // Index 1: التسميع
                AttendanceScreen(), // Index 2: الحضور
                AnnouncementsScreen(), // Index 3: الإعلانات
                ProfileScreen(), // Index 4: الملف الشخصي
              ],
            ),
          ),
        );
      },
    );
  }
}

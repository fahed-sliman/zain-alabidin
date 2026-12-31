import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../cubits/admin/admin_navigation_cubit.dart';
import '../admin_gate.dart';
import '../announcements/announcements_screen.dart';
import '../courses/courses_screen.dart';
import '../students/students_screen.dart';
import '../supervisors/supervisors_screen.dart';
import '../teachers/teachers_screen.dart';
import '../shared/widgets/admin_bottom_navigation.dart';
import '../../shared/widgets/app_close_app_dialog.dart';

class AdminMainWrapperScreen extends StatefulWidget {
  const AdminMainWrapperScreen({super.key});

  @override
  State<AdminMainWrapperScreen> createState() => _AdminMainWrapperScreenState();
}

class _AdminMainWrapperScreenState extends State<AdminMainWrapperScreen> {
  /// Each tab owns a navigator so pushed detail screens keep the bottom nav
  /// visible and preserve their own back stack.
  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    AdminBottomNavigation.items.length,
    (_) => GlobalKey<NavigatorState>(),
  );

  static const Map<AdminTab, Widget> _pages = <AdminTab, Widget>{
    AdminTab.courses: AdminCoursesScreen(),
    AdminTab.students: AdminStudentsScreen(),
    AdminTab.teachers: AdminTeachersScreen(),
    AdminTab.supervisors: AdminSupervisorsScreen(),
    AdminTab.announcements: AdminAnnouncementsScreen(),
  };

  List<AdminNavItem> get _tabs => AdminBottomNavigation.visibleItems(
    isSuperAdmin: AdminRoleScope.isSuperAdminOf(context),
  );

  int _safeIndex(int index) {
    final length = _tabs.length;
    return index < 0 || index >= length ? 0 : index;
  }

  void _onTabTap(int index) {
    final cubit = context.read<AdminNavigationCubit>();
    if (index == cubit.state) {
      _navigatorForKey(index).currentState?.popUntil((route) => route.isFirst);
      return;
    }
    cubit.changeTab(index);
  }

  void _onPopInvoked(bool didPop, Object? result) {
    if (didPop) return;

    final currentIndex = _safeIndex(context.read<AdminNavigationCubit>().state);
    final tabNavigator = _navigatorForKey(currentIndex).currentState;
    if (tabNavigator != null && tabNavigator.canPop()) {
      tabNavigator.pop();
      return;
    }

    if (currentIndex != 0) {
      context.read<AdminNavigationCubit>().changeTab(0);
      return;
    }

    _confirmCloseApp();
  }

  Future<void> _confirmCloseApp() async {
    await showCloseAppConfirmDialog(context);
  }

  GlobalKey<NavigatorState> _navigatorForKey(int visibleIndex) {
    final tab = _tabs[visibleIndex].tab;
    final staticIndex = AdminBottomNavigation.items.indexWhere(
      (item) => item.tab == tab,
    );
    return _navigatorKeys[staticIndex];
  }

  Navigator _tabNavigator(int visibleIndex) {
    final tab = _tabs[visibleIndex].tab;
    return Navigator(
      key: _navigatorForKey(visibleIndex),
      onGenerateRoute: (_) =>
          MaterialPageRoute<dynamic>(builder: (_) => _pages[tab]!),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminNavigationCubit, int>(
      builder: (context, state) {
        final currentIndex = _safeIndex(state);
        final isSuperAdmin = AdminRoleScope.isSuperAdminOf(context);

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: _onPopInvoked,
          child: Scaffold(
            bottomNavigationBar: AdminBottomNavigation(
              currentIndex: currentIndex,
              isSuperAdmin: isSuperAdmin,
              onTap: _onTabTap,
            ),
            body: IndexedStack(
              index: currentIndex,
              children: List.generate(_tabs.length, _tabNavigator),
            ),
          ),
        );
      },
    );
  }
}

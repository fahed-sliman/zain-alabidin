import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../cubits/teacher/teacher_navigation_cubit.dart';
import '../announcements/teacher_announcements_screen.dart';
import '../home/teacher_home_screen.dart';
import '../profile/teacher_profile_screen.dart';
import '../shared/widgets/teacher_bottom_navigation.dart';
import '../../shared/widgets/app_close_app_dialog.dart';

class TeacherMainWrapperScreen extends StatefulWidget {
  const TeacherMainWrapperScreen({super.key});

  @override
  State<TeacherMainWrapperScreen> createState() =>
      _TeacherMainWrapperScreenState();
}

class _TeacherMainWrapperScreenState extends State<TeacherMainWrapperScreen> {
  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    TeacherBottomNavigation.items.length,
    (_) => GlobalKey<NavigatorState>(),
  );

  static const Map<TeacherTab, Widget> _pages = <TeacherTab, Widget>{
    TeacherTab.home: TeacherHomeScreen(),
    TeacherTab.announcements: TeacherAnnouncementsScreen(),
    TeacherTab.profile: TeacherProfileScreen(),
  };

  int _safeIndex(int index) {
    final length = TeacherBottomNavigation.items.length;
    return index < 0 || index >= length ? 0 : index;
  }

  void _onTabTap(int index) {
    final cubit = context.read<TeacherNavigationCubit>();
    if (index == cubit.state) {
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
      return;
    }
    cubit.changeTab(index);
  }

  void _onPopInvoked(bool didPop, Object? result) {
    if (didPop) return;

    final currentIndex = _safeIndex(
      context.read<TeacherNavigationCubit>().state,
    );
    final tabNavigator = _navigatorKeys[currentIndex].currentState;
    if (tabNavigator != null && tabNavigator.canPop()) {
      tabNavigator.pop();
      return;
    }

    if (currentIndex != 0) {
      context.read<TeacherNavigationCubit>().changeTab(0);
      return;
    }

    _confirmCloseApp();
  }

  Future<void> _confirmCloseApp() async {
    await showCloseAppConfirmDialog(context);
  }

  Navigator _tabNavigator(int index) {
    final tab = TeacherBottomNavigation.items[index].tab;
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: (_) =>
          MaterialPageRoute<dynamic>(builder: (_) => _pages[tab]!),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TeacherNavigationCubit, int>(
      builder: (context, state) {
        final currentIndex = _safeIndex(state);

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: _onPopInvoked,
          child: Scaffold(
            bottomNavigationBar: TeacherBottomNavigation(
              currentIndex: currentIndex,
              onTap: _onTabTap,
            ),
            body: IndexedStack(
              index: currentIndex,
              children: List.generate(
                TeacherBottomNavigation.items.length,
                _tabNavigator,
              ),
            ),
          ),
        );
      },
    );
  }
}

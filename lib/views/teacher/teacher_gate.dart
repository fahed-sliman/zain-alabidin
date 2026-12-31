import 'package:flutter/material.dart';

import '../../app/app_router.dart';
import '../../app/injection.dart';
import '../../core/services/auth_service.dart';
import '../../core/constants/app_strings.dart';
import '../shared/widgets/app_loading.dart';

/// Guards teacher routes against deep links by non-teacher accounts.
class TeacherGate extends StatefulWidget {
  final Widget child;

  const TeacherGate({super.key, required this.child});

  @override
  State<TeacherGate> createState() => _TeacherGateState();
}

class _TeacherGateState extends State<TeacherGate> {
  bool _allowed = false;

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  Future<void> _checkRole() async {
    final role = await getIt<AuthService>().readRole() ?? '';
    final isTeacher = role == 'teacher';
    if (!mounted) return;

    if (!isTeacher) {
      final navigator = appNavigatorKey.currentState ?? Navigator.of(context);
      navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
      return;
    }

    setState(() => _allowed = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_allowed) return const AppLoadingScaffold(message: AppStrings.loading);
    return widget.child;
  }
}

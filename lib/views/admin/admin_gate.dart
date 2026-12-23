import 'package:flutter/material.dart';

import '../../app/app_router.dart';
import '../../app/injection.dart';
import '../../core/services/auth_service.dart';
import '../../core/constants/app_strings.dart';
import '../shared/widgets/app_loading.dart';

/// Exposes the admin's privilege level to the shell without a second async
/// read. Regular admins get `false`; `super_admin` additionally sees the
/// supervisors tab.
class AdminRoleScope extends InheritedWidget {
  const AdminRoleScope({
    super.key,
    required this.isSuperAdmin,
    required super.child,
  });

  final bool isSuperAdmin;

  static AdminRoleScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdminRoleScope>();

  static bool isSuperAdminOf(BuildContext context) =>
      maybeOf(context)?.isSuperAdmin ?? false;

  @override
  bool updateShouldNotify(AdminRoleScope oldWidget) =>
      isSuperAdmin != oldWidget.isSuperAdmin;
}

/// Guards admin routes against deep links by non-admin accounts.
class AdminGate extends StatefulWidget {
  final Widget child;

  const AdminGate({super.key, required this.child});

  @override
  State<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<AdminGate> {
  bool _allowed = false;
  bool _isSuperAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  Future<void> _checkRole() async {
    final authService = getIt<AuthService>();
    // Read role once from secure storage (fast) and decide immediately.
    final role = await authService.readRole() ?? '';
    final isAdmin = role == 'admin' || role == 'super_admin';
    final isSuperAdmin = role == 'super_admin';
    if (!mounted) return;

    if (!isAdmin) {
      final navigator = appNavigatorKey.currentState ?? Navigator.of(context);
      navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
      return;
    }

    setState(() {
      _isSuperAdmin = isSuperAdmin;
      _allowed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_allowed) return const AppLoadingScaffold(message: AppStrings.loading);

    return AdminRoleScope(isSuperAdmin: _isSuperAdmin, child: widget.child);
  }
}

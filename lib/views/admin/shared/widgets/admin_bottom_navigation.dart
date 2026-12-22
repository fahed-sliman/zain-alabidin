import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';

/// The admin tabs, in display order.
enum AdminTab { courses, students, teachers, supervisors, announcements }

/// A single tab in the admin bottom navigation.
class AdminNavItem {
  final AdminTab tab;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const AdminNavItem({
    required this.tab,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

class AdminBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isSuperAdmin;

  const AdminBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.isSuperAdmin = false,
  });

  static const List<AdminNavItem> items = [
    AdminNavItem(
      tab: AdminTab.courses,
      label: AppStrings.adminCoursesTitle,
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
    ),
    AdminNavItem(
      tab: AdminTab.students,
      label: AppStrings.adminStudentsTitle,
      icon: Icons.school_outlined,
      activeIcon: Icons.school_rounded,
    ),
    AdminNavItem(
      tab: AdminTab.teachers,
      label: AppStrings.adminTeachersTitle,
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups_rounded,
    ),
    AdminNavItem(
      tab: AdminTab.supervisors,
      label: AppStrings.adminSupervisorsTitle,
      icon: Icons.person_outline,
      activeIcon: Icons.person,
    ),
    AdminNavItem(
      tab: AdminTab.announcements,
      label: AppStrings.adminAnnouncementsTitle,
      icon: Icons.notifications_none_rounded,
      activeIcon: Icons.notifications_rounded,
    ),
  ];

  /// Supervisors is a super-admin-only tab; all other tabs are unchanged.
  static List<AdminNavItem> visibleItems({required bool isSuperAdmin}) {
    return items
        .where((item) => isSuperAdmin || item.tab != AdminTab.supervisors)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tabs = visibleItems(isSuperAdmin: isSuperAdmin);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXL),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
            blurRadius: 15,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.p8,
            horizontal: AppDimensions.p4,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(tabs.length, (index) {
              final item = tabs[index];
              final isSelected = currentIndex == index;
              final color = isSelected
                  ? (isDark
                        ? theme.colorScheme.primary
                        : AppColors.adminNavActive)
                  : (isDark
                        ? AppColors.textMutedDark
                        : AppColors.adminNavInactive);

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected ? item.activeIcon : item.icon,
                        color: color,
                        size: AppDimensions.iconL,
                      ),
                      const SizedBox(height: AppDimensions.p4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            item.label,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: AppDimensions.fontNavLabel,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: color,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

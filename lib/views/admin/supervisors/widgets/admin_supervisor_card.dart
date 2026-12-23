import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../models/admin/admin_supervisor.dart';
import '../../../shared/widgets/app_card.dart';

class AdminSupervisorCard extends StatelessWidget {
  final AdminSupervisor supervisor;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  const AdminSupervisorCard({
    super.key,
    required this.supervisor,
    this.onTap,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nameColor = isDark ? Colors.white : AppColors.textDark;
    final emailColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final avatarBg = isDark
        ? AppColors.primary.withValues(alpha: 0.14)
        : AppColors.avatarBg;
    final avatarBorder = isDark
        ? AppColors.primaryLight.withValues(alpha: 0.35)
        : AppColors.adminGreen.withValues(alpha: 0.25);
    final avatarIconColor = isDark ? AppColors.primaryLight : AppColors.adminGreen;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppDimensions.p12),
      padding: const EdgeInsets.all(AppDimensions.p16),
      borderRadius: AppDimensions.radius2XL,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: avatarBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: avatarBorder),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.person_outline_rounded,
                  color: avatarIconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppDimensions.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Text(
                      supervisor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: nameColor,
                        height: 1.2,
                      ),
                    ),
                    if (supervisor.email.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          supervisor.email,
                          textDirection: TextDirection.ltr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: emailColor,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                    if (supervisor.joinedAt.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        supervisor.joinedAt,
                        style: TextStyle(
                          fontSize: 12,
                          color: emailColor,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.p8),
              _StatusPill(isActive: supervisor.isActive),
            ],
          ),
          const SizedBox(height: AppDimensions.p16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: onEdit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentGold,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    AppColors.accentGold.withValues(alpha: 0.55),
                disabledForegroundColor: Colors.white.withValues(alpha: 0.9),
                elevation: 1.5,
                shadowColor: AppColors.accentGold.withValues(alpha: 0.35),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: const Text(
                AppStrings.adminActionEdit,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final bool isActive;
  const _StatusPill({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isActive
        ? (isDark
            ? AppColors.primary.withValues(alpha: 0.16)
            : AppColors.adminInputBg)
        : (isDark ? Colors.white10 : AppColors.lightScaffold);
    final border = isActive
        ? (isDark
            ? AppColors.primaryLight.withValues(alpha: 0.35)
            : AppColors.adminGreen.withValues(alpha: 0.28))
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);
    final fg = isActive
        ? (isDark ? AppColors.primaryLight : AppColors.adminGreen)
        : (isDark ? Colors.white70 : AppColors.textMuted);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusRound),
        border: Border.all(color: border),
      ),
      child: Text(
        isActive ? AppStrings.statusActive : AppStrings.statusInactive,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

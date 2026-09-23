import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class SelectChildHeader extends StatelessWidget {
  const SelectChildHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 130,
          width: 260,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: -130,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCardBackground
                        : AppColors.circleBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        bottom: 15,
                        child: SizedBox(
                          width: 190,
                          height: 190,
                          child: Image.asset(
                            'assets/images/mosque_logo.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.mosque,
                              size: 80,
                              color: isDark
                                  ? const Color(0xFFC59B27)
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Positioned(
                bottom: -6,
                child: CircleAvatar(
                  radius: 6,
                  backgroundColor: Color(0xFFBB923C),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 36),

        // Title
        Text(
          'اختر أحد أبنائك',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.primary,
          ),
        ),
        const SizedBox(height: 6),

        // Subtitle
        Text(
          'تابع تقدم أبنائك من مكان واحد',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.white70 : AppColors.secondary,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
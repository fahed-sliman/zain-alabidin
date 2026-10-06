import 'package:flutter/material.dart';
import '../../shared/widgets/app_header_bar.dart';

class CoursesHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBackTap;
  final bool centerTitle;

  const CoursesHeader({
    super.key,
    required this.title,
    required this.onBackTap,
    this.centerTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppHeaderBar(
      title: title,
      centerTitle: centerTitle,
      leading: HeaderCircleButton(
        icon: Icons.arrow_forward_ios_rounded,
        onTap: onBackTap,
        iconSize: 18,
      ),
    );
  }
}

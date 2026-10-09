import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';

/// Announcement cover image.
///
/// Accepts a remote URL (`Image.network`) or a bundled asset path
/// (`Image.asset`), falling back to the mosque logo when the request fails
/// (assumption A3).
class AnnouncementCoverImage extends StatelessWidget {
  final String imageUrl;
  final double height;
  final BorderRadius borderRadius;

  const AnnouncementCoverImage({
    super.key,
    required this.imageUrl,
    this.height = 180,
    this.borderRadius = BorderRadius.zero,
  });

  bool get _isRemote => imageUrl.startsWith('http');

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: imageUrl.isEmpty
            ? _logo()
            : _isRemote
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _logo(),
              )
            : Image.asset(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _logo(),
              ),
      ),
    );
  }

  Widget _logo() {
    return Image.asset(
      AppAssets.mosqueLogo,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.avatarBg,
      alignment: Alignment.center,
      child: const Icon(
        Icons.campaign_rounded,
        size: 48,
        color: AppColors.primary,
      ),
    );
  }
}

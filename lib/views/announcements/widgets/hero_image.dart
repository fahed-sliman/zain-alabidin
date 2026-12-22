import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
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

  bool get _isAsset => imageUrl.startsWith('assets/');

  /// Backend attachment paths are relative (`uploads/...`); bundled assets are
  /// the only non-remote values that should be loaded with `Image.asset`.
  String get _resolvedUrl {
    if (imageUrl.startsWith('http') || _isAsset) return imageUrl;
    final path = imageUrl.startsWith('/') ? imageUrl : '/$imageUrl';
    return '${AppConfig.baseUrl}$path';
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = _resolvedUrl;
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: imageUrl.isEmpty
            ? _logo()
            : _isAsset
            ? Image.asset(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _logo(),
              )
            : Image.network(
                resolvedUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: AppColors.avatarBg,
                    alignment: Alignment.center,
                    child: const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  );
                },
                errorBuilder: (_, _, _) => _logo(),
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

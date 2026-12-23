import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';

/// Shared image picker field with pre-pick Arabic rationale dialog.
///
/// Uses the system photo picker (no Android 13+ media permission required).
class AppImagePickerField extends StatelessWidget {
  final String label;
  final String? selectedPath;
  final String? existingImageUrl;
  final ValueChanged<String?> onChanged;
  final double height;

  const AppImagePickerField({
    super.key,
    required this.label,
    required this.selectedPath,
    required this.onChanged,
    this.existingImageUrl,
    this.height = 110,
  });

  // Matches backend StorageService image limit (5 MB).
  static const int maxBytes = 5 * 1024 * 1024;

  static Future<bool> confirmRationale(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.imagePickerRationaleTitle),
        content: const Text(AppStrings.imagePickerRationaleBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.imagePickerChoose),
          ),
        ],
      ),
    );
    return result == true;
  }

  static Future<String?> pickImage(BuildContext context) async {
    final ok = await confirmRationale(context);
    if (!ok) return null;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (picked == null) return null;
      final file = File(picked.path);
      final len = await file.length();
      if (len > maxBytes) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AppStrings.imageTooLarge)),
          );
        }
        return null;
      }
      return picked.path;
    } catch (e) {
      debugPrint('[ImagePicker] pick failed: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.pickImageError)),
        );
      }
      return null;
    }
  }

  Future<void> _pick(BuildContext context) async {
    final path = await pickImage(context);
    if (path != null) onChanged(path);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rawPath = selectedPath;
    final localPath =
        rawPath != null && rawPath.isNotEmpty && !kIsWeb ? rawPath : null;
    final remoteUrl = AppConfig.resolveUrl(existingImageUrl);
    final hasPreview = localPath != null || remoteUrl.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.accentGold : AppColors.adminGreen,
          ),
        ),
        const SizedBox(height: AppDimensions.p8),
        InkWell(
          onTap: () => _pick(context),
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          child: Container(
            height: height,
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkInputBackground : AppColors.adminInputBg,
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              border: Border.all(
                color: isDark ? Colors.white24 : AppColors.adminInputBorder,
                width: 1.5,
              ),
            ),
            child: hasPreview
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        localPath != null
                            ? Image.file(File(localPath), fit: BoxFit.cover)
                            : Image.network(
                                remoteUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Icon(
                                  Icons.image_outlined,
                                  size: 40,
                                  color: isDark
                                      ? AppColors.accentGold
                                      : AppColors.adminGreen,
                                ),
                              ),
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Row(
                            children: [
                              _ActionPill(
                                icon: Icons.swap_horiz,
                                tooltip: AppStrings.imagePickerChange,
                                onTap: () => _pick(context),
                              ),
                              const SizedBox(width: 6),
                              _ActionPill(
                                icon: Icons.close,
                                tooltip: AppStrings.imagePickerRemove,
                                onTap: () => onChanged(null),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.image_outlined,
                        size: 40,
                        color: isDark ? AppColors.accentGold : AppColors.adminGreen,
                      ),
                      const SizedBox(height: AppDimensions.p8),
                      Text(
                        AppStrings.adminUploadPhotoPrompt,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.accentGold : AppColors.adminGreen,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: AppDimensions.p12),
      ],
    );
  }
}

class _ActionPill extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _ActionPill({required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
        padding: const EdgeInsets.all(6),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }
}

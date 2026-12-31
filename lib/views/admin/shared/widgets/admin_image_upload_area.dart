import 'package:flutter/material.dart';

import '../../../shared/widgets/app_image_picker_field.dart';

/// Admin wrapper around the shared [AppImagePickerField].
///
/// Kept as a thin adapter to preserve existing call sites.
class AdminImageUploadArea extends StatelessWidget {
  final String label;
  final String? selectedPath;
  final String? existingImageUrl;
  final ValueChanged<String?>? onChanged;
  final VoidCallback? onTap;

  const AdminImageUploadArea({
    super.key,
    required this.label,
    this.selectedPath,
    this.existingImageUrl,
    this.onChanged,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Legacy onTap callers are preserved.
    if (onTap != null && onChanged == null) {
      return _LegacyTapArea(label: label, onTap: onTap!);
    }
    return AppImagePickerField(
      label: label,
      selectedPath: selectedPath,
      existingImageUrl: existingImageUrl,
      onChanged: onChanged ?? (_) {},
    );
  }
}

class _LegacyTapArea extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _LegacyTapArea({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppImagePickerField(
      label: label,
      selectedPath: null,
      onChanged: (_) => onTap(),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../shared/widgets/app_image_picker_field.dart';

/// Multi-image attachment picker for announcement create/edit forms.
class AnnouncementAttachmentsPicker extends StatelessWidget {
  final List<String> paths;
  final ValueChanged<List<String>> onChanged;

  const AnnouncementAttachmentsPicker({
    super.key,
    required this.paths,
    required this.onChanged,
  });

  Future<void> _pick(BuildContext context) async {
    final ok = await AppImagePickerField.confirmRationale(context);
    if (!ok) return;
    try {
      final picked = await ImagePicker().pickMultiImage(imageQuality: 85, maxWidth: 1920);
      if (picked.isEmpty) return;
      final accepted = <String>[];
      for (final item in picked) {
        final len = await File(item.path).length();
        if (len > AppImagePickerField.maxBytes) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text(AppStrings.attachmentTooLarge)),
            );
          }
          continue;
        }
        accepted.add(item.path);
      }
      if (accepted.isEmpty) return;
      onChanged([...paths, ...accepted]);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.pickImageError)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.adminAnnouncementImage,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.accentGold : AppColors.adminGreen,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _pick(context),
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: const Text(AppStrings.imagePickerChoose),
        ),
        if (paths.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int i = 0; i < paths.length; i++)
                Stack(
                  children: [
                    SizedBox(
                      width: 96,
                      height: 96,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(File(paths[i]), fit: BoxFit.cover),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: InkWell(
                        onTap: () => onChanged([
                          for (int j = 0; j < paths.length; j++)
                            if (j != i) paths[j],
                        ]),
                        child: const CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.black54,
                          child: Icon(Icons.close, size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ],
    );
  }
}

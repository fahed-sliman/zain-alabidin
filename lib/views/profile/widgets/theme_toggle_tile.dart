import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/theme_bloc/theme_bloc.dart';
import '../../../core/theme/theme_bloc/theme_event.dart';
import '../../../core/theme/theme_bloc/theme_state.dart';
import '../../shared/widgets/app_menu_tile.dart';

/// Dark-mode switch row on Profile. Rebuilds on `ThemeBloc` so the icon and
/// switch always match the current theme.
class ThemeToggleTile extends StatelessWidget {
  const ThemeToggleTile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState.themeMode == ThemeMode.dark;

        return AppMenuTile(
          icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
          title: AppStrings.darkMode,
          subtitle: AppStrings.darkModeSubtitle,
          onTap: () => context.read<ThemeBloc>().add(ToggleThemeEvent()),
          trailing: Switch(
            value: isDark,
            onChanged: (_) => context.read<ThemeBloc>().add(ToggleThemeEvent()),
          ),
        );
      },
    );
  }
}

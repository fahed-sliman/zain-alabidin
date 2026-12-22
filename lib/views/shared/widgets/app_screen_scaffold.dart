import 'package:flutter/material.dart';

import 'app_header_bar.dart';
import 'background_scaffold.dart';

/// The standard screen shell: background + header bar + expanded body.
///
/// Every screen uses this so the header, safe-area handling and background are
/// identical across the app, and each screen file shrinks to just its content.
class AppScreenScaffold extends StatelessWidget {
  /// Header title. Pass `null` for screens that supply a custom [titleWidget]
  /// (e.g. the avatar + name row on Home).
  final String? title;

  /// Extra content rendered instead of [title] (an icon, an avatar, …).
  final Widget? titleWidget;

  final bool centerTitle;

  /// Standard circular back button. Ignored when [leading] is provided.
  final VoidCallback? onBack;

  final Widget? leading;
  final List<Widget>? actions;
  final Widget body;
  final Widget? floatingActionButton;
  final bool showBackground;
  final bool resizeToAvoidBottomInset;

  /// Whole-header override for screens with a bespoke header (e.g. `HomeHeader`).
  /// When set, [title] / [titleWidget] / [onBack] / [leading] / [actions] are ignored.
  final Widget? header;

  const AppScreenScaffold({
    super.key,
    this.header,
    this.title,
    this.titleWidget,
    this.centerTitle = true,
    this.onBack,
    this.leading,
    this.actions,
    required this.body,
    this.floatingActionButton,
    this.showBackground = true,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      showBackground: showBackground,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      floatingActionButton: floatingActionButton,
      child: Column(
        children: [
          header ??
              AppHeaderBar(
                title: title,
                titleWidget: titleWidget,
                centerTitle: centerTitle,
                leading:
                    leading ??
                    (onBack == null
                        ? null
                        : HeaderCircleButton(
                            icon: Icons.chevron_left_rounded,
                            onTap: onBack,
                            iconSize: 26,
                          )),
                actions: actions,
              ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

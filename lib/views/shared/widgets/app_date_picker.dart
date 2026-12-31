import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_ext.dart';

/// Opens the brand-matched Arabic calendar dialog.
///
/// Returns the picked day (time stripped) or `null` when dismissed.
Future<DateTime?> showAppDatePicker(
  BuildContext context, {
  required String title,
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  final now = _dateOnly(DateTime.now());
  final first = _dateOnly(firstDate ?? DateTime(1900));
  final last = _dateOnly(lastDate ?? now);
  final fallback = _dateOnly(DateTime(last.year - 10, last.month, last.day));
  final initial = _clampDate(
    initialDate == null ? fallback : _dateOnly(initialDate),
    first,
    last,
  );
  return showDialog<DateTime>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => _AppDatePickerDialog(
      title: title,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    ),
  );
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime _clampDate(DateTime date, DateTime first, DateTime last) {
  if (date.isBefore(first)) return first;
  if (date.isAfter(last)) return last;
  return date;
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class _AppDatePickerDialog extends StatefulWidget {
  final String title;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  const _AppDatePickerDialog({
    required this.title,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_AppDatePickerDialog> createState() => _AppDatePickerDialogState();
}

class _AppDatePickerDialogState extends State<_AppDatePickerDialog> {
  late DateTime _selectedDate;
  late DateTime _focusedMonth;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _focusedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
  }

  bool _canShowMonth(DateTime month) {
    final firstMonth = DateTime(widget.firstDate.year, widget.firstDate.month, 1);
    final lastMonth = DateTime(widget.lastDate.year, widget.lastDate.month, 1);
    return !month.isBefore(firstMonth) && !month.isAfter(lastMonth);
  }

  void _shiftMonth(int delta) {
    final next = DateTime(_focusedMonth.year, _focusedMonth.month + delta, 1);
    if (!_canShowMonth(next)) return;
    setState(() => _focusedMonth = next);
  }

  void _shiftYear(int delta) {
    final next = DateTime(_focusedMonth.year + delta, _focusedMonth.month, 1);
    if (!_canShowMonth(next)) return;
    setState(() => _focusedMonth = next);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCardBackground : Colors.white;
    final headerBg = isDark ? AppColors.primaryDark : AppColors.primary;
    final textColor = isDark ? Colors.white : AppColors.textDark;
    final mutedColor =
        isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final borderColor = isDark
        ? AppColors.accentGold.withValues(alpha: 0.35)
        : AppColors.primary.withValues(alpha: 0.14);
    final accent = isDark ? AppColors.accentGold : AppColors.primary;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: cardBg,
        clipBehavior: Clip.antiAlias,
        elevation: 8,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.p16,
          vertical: AppDimensions.p24,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radius2XL),
          side: BorderSide(color: borderColor, width: 1.2),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.p20,
                    vertical: AppDimensions.p16,
                  ),
                  decoration: BoxDecoration(
                    color: headerBg,
                    border: const Border(
                      bottom: BorderSide(
                        color: AppColors.accentGold,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.14),
                          border: Border.all(
                            color: AppColors.accentGold,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.calendar_month_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.p12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatDisplayDate(_selectedDate),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accentGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppDimensions.p16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          _NavButton(
                            icon: Icons.keyboard_double_arrow_right_rounded,
                            tooltip: AppStrings.datePickerPrevYear,
                            onTap: _canShowMonth(
                              DateTime(
                                _focusedMonth.year - 1,
                                _focusedMonth.month,
                                1,
                              ),
                            )
                                ? () => _shiftYear(-1)
                                : null,
                            color: accent,
                          ),
                          _NavButton(
                            icon: Icons.keyboard_arrow_right_rounded,
                            tooltip: AppStrings.datePickerPrevMonth,
                            onTap: _canShowMonth(
                              DateTime(
                                _focusedMonth.year,
                                _focusedMonth.month - 1,
                                1,
                              ),
                            )
                                ? () => _shiftMonth(-1)
                                : null,
                            color: accent,
                          ),
                          Expanded(
                            child: Text(
                              '${AppStrings.monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ),
                          _NavButton(
                            icon: Icons.keyboard_arrow_left_rounded,
                            tooltip: AppStrings.datePickerNextMonth,
                            onTap: _canShowMonth(
                              DateTime(
                                _focusedMonth.year,
                                _focusedMonth.month + 1,
                                1,
                              ),
                            )
                                ? () => _shiftMonth(1)
                                : null,
                            color: accent,
                          ),
                          _NavButton(
                            icon: Icons.keyboard_double_arrow_left_rounded,
                            tooltip: AppStrings.datePickerNextYear,
                            onTap: _canShowMonth(
                              DateTime(
                                _focusedMonth.year + 1,
                                _focusedMonth.month,
                                1,
                              ),
                            )
                                ? () => _shiftYear(1)
                                : null,
                            color: accent,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.p8),
                      Row(
                        children: [
                          for (final weekday in AppStrings.weekdayNames)
                            Expanded(
                              child: Text(
                                weekday,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: mutedColor,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.p8),
                      _buildDayGrid(
                        isDark: isDark,
                        accent: accent,
                        textColor: textColor,
                      ),
                      const SizedBox(height: AppDimensions.p16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              key: const ValueKey('date-picker-cancel'),
                              onPressed: () =>
                                  Navigator.of(context).pop(null),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                side: BorderSide(
                                  color: isDark
                                      ? AppColors.darkBorder
                                      : AppColors.primary
                                          .withValues(alpha: 0.35),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusL,
                                  ),
                                ),
                              ),
                              child: Text(
                                AppStrings.cancel,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.white70
                                      : AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppDimensions.p12),
                          Expanded(
                            child: ElevatedButton(
                              key: const ValueKey('date-picker-confirm'),
                              onPressed: () =>
                                  Navigator.of(context).pop(_selectedDate),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusL,
                                  ),
                                ),
                              ),
                              child: const Text(
                                AppStrings.confirm,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDayGrid({
    required bool isDark,
    required Color accent,
    required Color textColor,
  }) {
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final leading = DateTime(
      _focusedMonth.year,
      _focusedMonth.month,
      1,
    ).weekday % 7;
    final today = _dateOnly(DateTime.now());

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 42,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) {
        final day = index - leading + 1;
        if (day < 1 || day > daysInMonth) {
          return const SizedBox.shrink();
        }
        final date = DateTime(_focusedMonth.year, _focusedMonth.month, day);
        final enabled =
            !date.isBefore(widget.firstDate) && !date.isAfter(widget.lastDate);
        final selected = _sameDay(date, _selectedDate);
        final isToday = _sameDay(date, today);

        Color? background;
        Color? foreground;
        Border? border;
        if (selected) {
          background = accent;
          foreground = Colors.white;
        } else if (isToday && enabled) {
          foreground = accent;
          border = Border.all(color: accent.withValues(alpha: 0.55));
        } else if (enabled) {
          foreground = textColor;
        } else {
          foreground = isDark ? Colors.white24 : AppColors.textMuted.withValues(alpha: 0.4);
        }

        return Padding(
          padding: const EdgeInsets.all(1),
          child: InkWell(
            key: ValueKey(
              'date-picker-day-${date.year}-${date.month}-${date.day}',
            ),
            onTap: enabled
                ? () => setState(() => _selectedDate = date)
                : null,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(10),
                border: border,
              ),
              child: Text(
                '$day',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      selected || isToday ? FontWeight.bold : FontWeight.w500,
                  color: foreground,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color color;

  const _NavButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 34, height: 34),
      padding: EdgeInsets.zero,
      icon: Icon(
        icon,
        size: 20,
        color: onTap == null ? color.withValues(alpha: 0.3) : color,
      ),
    );
  }
}

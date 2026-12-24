import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/formatters.dart';
import '../l10n/l10n.dart';
import '../theme/app_tokens.dart';

/// Shows a custom calendar date picker modal sheet styled after the
/// `dropdown_picker_theme` design reference, with quick chips and a localized
/// 7-column month grid.
Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  required DateTime initialDate,
}) {
  final normalizedInitial = DateTime(
    initialDate.year,
    initialDate.month,
    initialDate.day,
  );
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTokens.radiusCard),
      ),
    ),
    builder: (sheetContext) => _AppDatePickerSheet(
      initialDate: normalizedInitial,
    ),
  );
}

class _AppDatePickerSheet extends StatefulWidget {
  const _AppDatePickerSheet({required this.initialDate});

  final DateTime initialDate;

  @override
  State<_AppDatePickerSheet> createState() => _AppDatePickerSheetState();
}

class _AppDatePickerSheetState extends State<_AppDatePickerSheet> {
  late DateTime _selectedDate;
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _displayedMonth = DateTime(widget.initialDate.year, widget.initialDate.month);
  }

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _selectDate(DateTime date) {
    final normalized = _dayOnly(date);
    setState(() {
      _selectedDate = normalized;
      _displayedMonth = DateTime(normalized.year, normalized.month);
    });
  }

  void _shiftMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = l10n.localeName;

    final today = _dayOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));

    final quickOptions = [
      (label: l10n.datePickerYesterday, date: yesterday),
      (label: l10n.datePickerToday, date: today),
      (label: l10n.datePickerTomorrow, date: tomorrow),
    ];

    final monthLabel = DateFormat.yMMMM(locale).format(_displayedMonth);
    final daysInMonth = DateUtils.getDaysInMonth(
      _displayedMonth.year,
      _displayedMonth.month,
    );
    // DateTime.weekday: 1=Mon .. 7=Sun -> offset for Sunday-first grid (0..6)
    final firstDayWeekday =
        DateTime(_displayedMonth.year, _displayedMonth.month, 1).weekday % 7;
    final totalCells = firstDayWeekday + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    // Sunday-first narrow weekday headers using intl for localized scripts.
    final sundayBase = DateTime(2026, 12, 20); // Sunday
    final weekdayLabels = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale).format(sundayBase.add(Duration(days: i))),
    ];

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.space16,
          AppTokens.space16,
          AppTokens.space16,
          AppTokens.space24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Month navigation + label
            Row(
              children: [
                IconButton(
                  tooltip: l10n.datePickerPreviousMonth,
                  onPressed: () => _shiftMonth(-1),
                  icon: Icon(Icons.chevron_left, color: colors.secondary),
                ),
                Expanded(
                  child: Text(
                    monthLabel,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.datePickerNextMonth,
                  onPressed: () => _shiftMonth(1),
                  icon: Icon(Icons.chevron_right, color: colors.secondary),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            // Quick date chips
            Wrap(
              spacing: AppTokens.space8,
              runSpacing: AppTokens.space8,
              alignment: WrapAlignment.center,
              children: [
                for (final option in quickOptions)
                  _QuickDatePill(
                    label: option.label,
                    selected: _isSameDay(_selectedDate, option.date),
                    onTap: () => _selectDate(option.date),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            // Weekday headers
            Row(
              children: [
                for (final label in weekdayLabels)
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            // 7-column custom calendar grid
            for (var row = 0; row < rowCount; row++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppTokens.space4),
                child: Row(
                  children: [
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: _buildDayCell(
                          cellIndex: row * 7 + col,
                          firstDayOffset: firstDayWeekday,
                          daysInMonth: daysInMonth,
                          today: today,
                          colors: colors,
                          theme: theme,
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: AppTokens.space8),
            const Divider(),
            const SizedBox(height: AppTokens.space12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.eventFormDateLabel,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(width: AppTokens.space12),
                Flexible(
                  child: Text(
                    formatEventDate(locale, _selectedDate),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.secondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.commonCancel),
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(_selectedDate),
                    child: Text(l10n.datePickerSelect),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCell({
    required int cellIndex,
    required int firstDayOffset,
    required int daysInMonth,
    required DateTime today,
    required ColorScheme colors,
    required ThemeData theme,
  }) {
    final dayNumber = cellIndex - firstDayOffset + 1;
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox(height: 48);
    }

    final cellDate = DateTime(
      _displayedMonth.year,
      _displayedMonth.month,
      dayNumber,
    );
    final isSelected = _isSameDay(cellDate, _selectedDate);
    final isToday = _isSameDay(cellDate, today);

    return Center(
      child: Material(
        color: isSelected ? colors.primary : Colors.transparent,
        shape: CircleBorder(
          side: isToday && !isSelected
              ? BorderSide(color: colors.secondary, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _selectDate(cellDate),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: 44,
              maxWidth: 48,
              minHeight: 48,
              maxHeight: 48,
            ),
            child: Center(
              child: Text(
                '$dayNumber',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isSelected
                      ? colors.onPrimary
                      : (isToday ? colors.secondary : colors.onSurface),
                  fontWeight:
                      isSelected || isToday ? FontWeight.w700 : FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickDatePill extends StatelessWidget {
  const _QuickDatePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color:
            selected ? colors.secondaryContainer : colors.surfaceContainerHigh,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
                vertical: AppTokens.space8,
              ),
              child: Center(
                widthFactor: 1.0,
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? colors.onSecondaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/time/calendar_date.dart';

/// A read-only field that shows a calendar date and opens a date picker.
///
/// [value] and the date passed to [onChanged] are calendar dates (UTC
/// midnight, see [CalendarDate]).
class DateFormField extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.helperText,
    this.errorText,
    super.key,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? helperText;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _pick(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          helperText: helperText,
          errorText: errorText,
          helperMaxLines: 2,
          errorMaxLines: 2,
          suffixIcon: const Icon(Symbols.calendar_today_rounded),
        ),
        child: Text(DateFormat.yMMMd(locale).format(value)),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value.toLocalCalendarDate(),
      firstDate: firstDate.toLocalCalendarDate(),
      lastDate: lastDate.toLocalCalendarDate(),
    );
    if (picked != null) {
      onChanged(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }
}

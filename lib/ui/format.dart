const _months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

String monthName(DateTime d) => _months[d.month - 1];
String monthShort(DateTime d) => _months[d.month - 1].substring(0, 3);
String dayName(DateTime d) => _days[d.weekday - 1];
String dayShort(DateTime d) => _days[d.weekday - 1].substring(0, 3);

/// "SATURDAY, DECEMBER 19" style (callers upper-case via Caps).
String longDate(DateTime d) => '${dayName(d)}, ${monthName(d)} ${d.day}';
String shortDate(DateTime d) => '${monthShort(d)} ${d.day}, ${d.year}';

String hhmm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
String ss(DateTime d) => d.second.toString().padLeft(2, '0');

String greeting(DateTime d) => d.hour < 12
    ? 'good morning'
    : d.hour < 18
        ? 'good afternoon'
        : 'good evening';

int daysUntil(DateTime target, DateTime now) {
  final a = DateTime(now.year, now.month, now.day);
  final b = DateTime(target.year, target.month, target.day);
  return b.difference(a).inDays;
}

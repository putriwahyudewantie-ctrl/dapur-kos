const List<String> _dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];
const List<String> _fullDayNames = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
const List<String> _fullMonthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String formatQuantity(double value) {
  if (value == 0.5) return '½';
  if (value == value.roundToDouble()) return value.round().toString();
  return value.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
}

String formatAmountUnit(double value, String unit) => '${formatQuantity(value)} $unit';

String formatDayShort(DateTime date) =>
    '${_dayNames[date.weekday - 1]} ${date.day}';

String formatDayIndex(DateTime date, int index) => 'H${index + 1}';

String formatDayFull(DateTime date) =>
    '${_fullDayNames[date.weekday - 1]}, ${date.day} ${_fullMonthNames[date.month - 1]}';

String formatCookedAt(DateTime value) =>
    '${value.day} ${_monthNames[value.month - 1]} ${value.year} · ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

String formatCookedDate(DateTime value) =>
    '${value.day} ${_monthNames[value.month - 1]} ${value.year}';

String formatDateRange(DateTime start, int horizonDays) {
  final end = start.add(Duration(days: horizonDays - 1));
  if (start.month == end.month && start.year == end.year) {
    return '${start.day}–${end.day} ${_monthNames[end.month - 1]} ${end.year}';
  }
  return '${start.day} ${_monthNames[start.month - 1]} – ${end.day} ${_monthNames[end.month - 1]} ${end.year}';
}

String? validateQuantity(String? value) {
  final n = int.tryParse(value?.trim() ?? '');
  if (n == null) return 'Enter a whole number';
  if (n < 1 || n > 99) return 'From 1 to 99';
  return null;
}

String? validateDueDate(
  DateTime? date, {
  required bool isNew,
  required DateTime now,
}) {
  if (date == null) return 'Pick a date';
  final today = DateTime(now.year, now.month, now.day);
  if (isNew && date.isBefore(today)) return 'The date is in the past';
  return null;
}

String? validateNote(String? value) =>
    (value != null && value.length > 200) ? 'At most 200 characters' : null;

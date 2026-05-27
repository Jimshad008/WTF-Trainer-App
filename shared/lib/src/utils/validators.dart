class Validators {
  static String? notEmpty(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field cannot be empty';
    }
    return null;
  }

  static String? futureDate(DateTime? date) {
    if (date == null) return 'Please select a date';
    if (date.isBefore(DateTime.now())) {
      return 'Please select a future date and time';
    }
    return null;
  }

  static String? maxLength(String? value, int max) {
    if (value != null && value.length > max) {
      return 'Maximum $max characters allowed';
    }
    return null;
  }
}

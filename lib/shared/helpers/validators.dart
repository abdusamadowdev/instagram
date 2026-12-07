/// Санҷиши майдонҳои форма (`TextFormField.validator`).
class Validators {
  Validators._();

  static String? required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Ин майдонро пур кунед' : null;

  static String? email(String? value) {
    final empty = required(value);
    if (empty != null) return empty;
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim());
    return ok ? null : 'Email нодуруст аст';
  }

  static String? password(String? value) {
    final empty = required(value);
    if (empty != null) return empty;
    return value!.length < 4 ? 'Ҳадди ақал 4 аломат' : null;
  }
}

// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МАЪЛУМОТИ САБТИ НОМ (RegisterDto дар Swagger).
// toJson() → JSON барои POST /Account/register.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
/// Схемаи Swagger `RegisterDto`. Ҳамаи 5 майдон лозим аст.
class RegisterModel {
  const RegisterModel({
    required this.userName,
    required this.fullName,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });

  final String userName;
  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;

  Map<String, dynamic> toJson() => {
    'userName': userName,
    'fullName': fullName,
    'email': email,
    'password': password,
    'confirmPassword': confirmPassword,
  };
}

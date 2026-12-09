// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: БАРҚАРОР КАРДАНИ ПАРОЛ дар ду қадам.
// Қадами 1: sendCode(email) → сервер ба почта код мефиристад (codeSent = true).
// Қадами 2: reset(код, парол) → парол иваз мешавад (done = true).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:team3/pages/login_register/services/auth_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// Барқарор кардани парол дар ду қадам:
/// 1) email → сервер ба почта код мефиристад;
/// 2) код + пароли нав → парол иваз мешавад.
class ForgotPasswordViewModel extends BaseViewModel {
  ForgotPasswordViewModel({AuthService? service})
    : _service = service ?? AuthService();

  final AuthService _service;

  /// `true` — код фиристода шуд, қадами 2.
  bool codeSent = false;

  /// `true` — парол иваз шуд.
  bool done = false;

  String email = '';

  // ▶ ҚАДАМИ 1: фиристодани код ба email.
  Future<bool> sendCode(String value) async {
    email = value.trim();
    final ok = await run(() => _service.forgotPassword(email));
    if (ok) {
      codeSent = true;
      update();
    }
    return ok;
  }

  // ▶ ҚАДАМИ 2: иваз кардани парол бо код.
  Future<bool> reset({
    required String code,
    required String password,
    required String confirmPassword,
  }) async {
    final ok = await run(
      () => _service.resetPassword(
        token: code.trim(),
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      ),
    );
    if (ok) {
      done = true;
      update();
    }
    return ok;
  }

  // ▶ Ба қадами 1 баргаштан (email-и дигар).
  void back() {
    codeSent = false;
    update();
  }
}

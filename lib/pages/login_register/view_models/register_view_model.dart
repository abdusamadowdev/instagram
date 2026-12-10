// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МАНТИҚИ САҲИФАИ САБТИ НОМ.
// register() → сабти ном ва пас аз он худкор login.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:team3/pages/login_register/models/register_model.dart';
import 'package:team3/pages/login_register/services/auth_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class RegisterViewModel extends BaseViewModel {
  RegisterViewModel({AuthService? service})
    : _service = service ?? AuthService();

  final AuthService _service;

  bool showPassword = false;

  // ▶ Нишон/пинҳон кардани парол.
  void togglePassword() {
    showPassword = !showPassword;
    update();
  }

  /// Пас аз register худкор login мекунем.
  // ▶ Сабти ном + худкор ворид шудан.
  Future<bool> register(RegisterModel model) => run(() async {
    await _service.register(model);
    await _service.login(model.userName, model.password);
  });
}

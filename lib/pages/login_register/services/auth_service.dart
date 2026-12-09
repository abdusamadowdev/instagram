// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ДАРХОСТҲО БА СЕРВЕР барои вуруд ва сабти ном.
// login → token нигоҳ дошта мешавад; register; forgotPassword (код ба почта);
// resetPassword (пароли нав бо код).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:team3/pages/login_register/models/register_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Endpoint-ҳои Account (ба ҷуз ChangePassword — он дар settings).
class AuthService {
  final ApiClient _api = ApiClient.instance;

  /// POST /Account/login — JSON { userName, password }. `data` = JWT token.
  // ▶ ВУРУД: token-ро мегирад ва нигоҳ медорад.
  Future<void> login(String userName, String password) async {
    final data = await _api.post(
      '/Account/login',
      body: {'userName': userName, 'password': password},
    );
    final token = data is String
        ? data
        : JsonReader.string(JsonReader.map(data), const ['token']);
    await TokenStorage.save(token);
  }

  /// POST /Account/register — JSON RegisterDto.
  // ▶ САБТИ НОМ.
  Future<void> register(RegisterModel model) =>
      _api.post('/Account/register', body: model.toJson());

  /// DELETE /Account/ForgotPassword?Email= (бале, DELETE — дар Swagger ҳамин хел аст).
  // ▶ КОД БА ПОЧТА барои барқарор кардани парол.
  Future<void> forgotPassword(String email) =>
      _api.delete('/Account/ForgotPassword', query: {'Email': email});

  /// DELETE /Account/ResetPassword — ҳама дар query.
  // ▶ ПАРОЛИ НАВ бо коди почта.
  Future<void> resetPassword({
    required String token,
    required String email,
    required String password,
    required String confirmPassword,
  }) => _api.delete(
    '/Account/ResetPassword',
    query: {
      'Token': token,
      'Email': email,
      'Password': password,
      'ConfirmPassword': confirmPassword,
    },
  );
}

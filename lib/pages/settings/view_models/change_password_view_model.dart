import 'package:team3/pages/settings/services/settings_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class ChangePasswordViewModel extends BaseViewModel {
  ChangePasswordViewModel({SettingsService? service})
    : _service = service ?? SettingsService();

  final SettingsService _service;

  Future<bool> changePassword(
    String oldPassword,
    String password,
    String confirm,
  ) => run(
    () => _service.changePassword(
      oldPassword: oldPassword,
      password: password,
      confirmPassword: confirm,
    ),
  );
}

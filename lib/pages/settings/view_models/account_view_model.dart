import 'package:team3/pages/settings/models/account_model.dart';
import 'package:team3/pages/settings/services/settings_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// «Центр аккаунтов»: маълумоти шахсӣ ва нест кардани аккаунт.
class AccountViewModel extends BaseViewModel {
  AccountViewModel({SettingsService? service})
    : _service = service ?? SettingsService();

  final SettingsService _service;

  AccountModel? account;

  Future<void> load() => run(() async {
    account = await _service.getAccount();
  });

  Future<bool> deleteAccount() => run(_service.deleteAccount);
}

import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/design/app_theme.dart';
import 'package:team3/shared/helpers/video_sound.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Барои гузариш ба Login аз ҷое, ки `context` нест (ҷавоби 401).
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TokenStorage.init();
  await AppLanguageStore.init();
  VideoSound.init();
  // Token кӯҳна шуд (401) → ба аккаунти дигар ё ба экрани Login.
  ApiClient.onUnauthorized = () =>
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        TokenStorage.isLoggedIn ? AppRoutes.shell : AppRoutes.login,
        (_) => false,
      );
  runApp(const InstagramApp());
}

class InstagramApp extends StatelessWidget {
  const InstagramApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Instagram',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.main,
      initialRoute: TokenStorage.isLoggedIn ? AppRoutes.shell : AppRoutes.login,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}

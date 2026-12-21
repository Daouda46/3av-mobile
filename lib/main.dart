import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sizer/sizer.dart';

import 'services/api_services.dart';
import 'services/session_timeout.dart';
import 'theme/app_theme.dart';
import 'sreems/auth_screem.dart';
import 'widgets/navbar_roots.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    final loggedIn = hasValidToken();
    if (loggedIn) SessionTimeout.instance.start();

    return GetMaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: '3AV',
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      // Toute interaction (tap, scroll…) relance le compte à rebours
      // d'inactivité de 2 minutes (voir SessionTimeout).
      builder: (context, child) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => SessionTimeout.instance.touch(),
        onPointerSignal: (_) => SessionTimeout.instance.touch(),
        // Respecte la taille de texte du téléphone, mais plafonnée à 130 %
        // pour que les écrans restent lisibles même en très grande police.
        child: MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.0,
          maxScaleFactor: 1.3,
          child: child!,
        ),
      ),
      home: Sizer(
        builder: (context, orientation, deviceType) {
          return loggedIn ? NavBarRoots() : const AuthScreen();
        },
      ),
    );
  }
}

/// Checks the stored token before the first screen is shown.
/// A missing or expired token sends the user to the login screen;
/// an expired one is also deleted.
bool hasValidToken() {
  final storage = GetStorage();
  // Sécurité : les anciennes versions écrivaient le jeton de connexion sur
  // le téléphone. Il est désormais gardé en mémoire seulement : on l'efface.
  storage.remove('access_token');
  final token = storage.read('token');
  if (token is String && token.isNotEmpty && !ApiService().isTokenExpired(token)) {
    return true;
  }
  if (token != null) storage.remove('token');
  return false;
}
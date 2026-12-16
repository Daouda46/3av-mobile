import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../constants/constants.dart';
import '../controllers/auth_controller.dart';
import '../widgets/ui/ui.dart';

/// Présence en ligne de l'utilisateur connecté.
///
/// - Envoie un signal au serveur toutes les [interval] tant que l'application
///   est ouverte (POST /presence/heartbeat) : c'est ce qui le fait apparaître
///   « en ligne » dans la liste des utilisateurs.
/// - La réponse contient les utilisateurs qui viennent de se connecter :
///   une alerte s'affiche alors en haut de l'écran.
/// - Démarré après la connexion, arrêté à la déconnexion.
class PresenceService with WidgetsBindingObserver {
  PresenceService._();
  static final PresenceService instance = PresenceService._();

  static const Duration interval = Duration(seconds: 30);

  Timer? _timer;
  bool _active = false;
  bool _observing = false;
  bool _sending = false;

  /// Heure serveur de la dernière vérification (pour ne recevoir
  /// que les nouvelles connexions).
  String? _since;

  void start() {
    _active = true;
    _since = null;
    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
    _beat();
    _restartTimer();
  }

  void stop() {
    _active = false;
    _timer?.cancel();
    _timer = null;
  }

  void _restartTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => _beat());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_active) return;
    if (state == AppLifecycleState.resumed) {
      _beat();
      _restartTimer();
    } else if (state == AppLifecycleState.paused) {
      // En arrière-plan : plus de signal, l'utilisateur passera « hors ligne ».
      _timer?.cancel();
    }
  }

  Future<void> _beat() async {
    if (!_active || _sending) return;
    if (!Get.isRegistered<AuthentificationController>()) return;
    final token = Get.find<AuthentificationController>().token;
    if (token.isEmpty) return;

    _sending = true;
    try {
      final response = await http
          .post(
            Uri.parse('$url/presence/heartbeat'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({if (_since != null) 'since': _since}),
          )
          .timeout(const Duration(seconds: 10));

      if (!_active || response.statusCode != 200) return;
      final data = json.decode(response.body) as Map<String, dynamic>;
      final logins = (data['new_logins'] as List?) ?? const [];
      _since = data['server_time']?.toString() ?? _since;

      if (logins.isNotEmpty) _announce(logins);
    } catch (_) {
      // Réseau indisponible : on réessaiera au prochain signal.
    } finally {
      _sending = false;
    }
  }

  void _announce(List logins) {
    String name(dynamic u) =>
        '${u['prenom'] ?? ''} ${u['nom'] ?? ''}'.trim();

    final first = logins.first;
    final others = logins.length - 1;
    final message = others == 0
        ? '${name(first)} vient de se connecter.'
        : '${name(first)} et $others autre${others > 1 ? 's' : ''} viennent de se connecter.';

    if (Get.isSnackbarOpen) Get.closeAllSnackbars();
    Get.snackbar(
      'Nouvelle connexion',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.white,
      colorText: AppColors.ink,
      margin: const EdgeInsets.all(16),
      borderRadius: 18,
      borderColor: AppColors.success.withValues(alpha: 0.3),
      borderWidth: 1,
      boxShadows: [
        BoxShadow(
          color: AppColors.success.withValues(alpha: 0.18),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
      icon: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: AppAvatar(
          name: name(first),
          image: first['image']?.toString(),
          size: 36,
          online: true,
        ),
      ),
      titleText: Text(
        'Nouvelle connexion',
        style: AppTheme.font(size: 14, weight: FontWeight.w800, color: AppColors.success),
      ),
      messageText: Text(message, style: AppTheme.font(size: 13, color: AppColors.body)),
      duration: const Duration(seconds: 4),
      animationDuration: const Duration(milliseconds: 350),
    );
  }
}

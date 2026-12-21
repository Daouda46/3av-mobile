import 'package:catalogue_3av/widgets/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

/// Changement de mot de passe.
///
/// [forced] : le membre utilise encore le mot de passe par défaut ; il doit
/// en choisir un nouveau avant d'accéder à l'application (pas de retour).
/// [currentPassword] : mot de passe saisi à la connexion, pour ne pas le
/// redemander dans ce cas.
class ChangePasswordPage extends StatefulWidget {
  final bool forced;
  final String? currentPassword;

  const ChangePasswordPage({super.key, this.forced = false, this.currentPassword});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final AuthentificationController _auth = Get.find<AuthentificationController>();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _currentController =
      TextEditingController(text: widget.currentPassword ?? '');
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _isLoading = false;
  bool _showPasswords = false;

  bool get _askCurrent => (widget.currentPassword ?? '').isEmpty;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /// Mêmes règles que le serveur : 8 caractères, une lettre, un chiffre,
  /// différent de l'actuel et pas un mot de passe trop courant.
  String? _validateNew(String? value) {
    final v = value ?? '';
    if (v.length < 8) return 'Au moins 8 caractères.';
    if (!RegExp(r'[A-Za-z]').hasMatch(v)) return 'Ajoutez au moins une lettre.';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Ajoutez au moins un chiffre.';
    if (v == _currentController.text) return "Doit être différent de l'actuel.";
    const common = ['password', '12345678', 'azerty123', 'motdepasse', 'password1'];
    if (common.contains(v.toLowerCase())) return 'Mot de passe trop courant.';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final result = await _auth.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
        confirmPassword: _confirmController.text,
      );
      final data = result['data'];
      if (result['status'] == 200) {
        AppFeedback.success(
          'Reconnectez-vous avec votre nouveau mot de passe.',
          title: 'Mot de passe modifié',
        );
        await _auth.logout();
      } else {
        // Première erreur de validation renvoyée par le serveur, sinon son message.
        String message = 'Le mot de passe n\'a pas pu être modifié.';
        if (data is Map) {
          final errors = data['errors'];
          if (errors is Map && errors.isNotEmpty) {
            final first = errors.values.first;
            if (first is List && first.isNotEmpty) message = '${first.first}';
          } else if (data['message'] is String) {
            message = data['message'];
          }
        }
        AppFeedback.error(message);
      }
    } catch (_) {
      AppFeedback.error('Impossible de joindre le serveur. Vérifiez votre connexion.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Changement obligatoire : impossible de revenir en arrière.
      canPop: !widget.forced,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(widget.forced ? 'Sécurisez votre compte' : 'Changer le mot de passe'),
          titleTextStyle: AppTheme.font(size: 18, weight: FontWeight.w800, color: Colors.white),
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          toolbarHeight: AppBarStyle.toolbarHeight,
          systemOverlayStyle: AppBarStyle.overlay,
          shape: AppBarStyle.shape,
          flexibleSpace: AppBarStyle.background,
          automaticallyImplyLeading: !widget.forced,
          actions: [
            if (widget.forced)
              TextButton(
                onPressed: _isLoading ? null : () => _auth.logout(),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('Déconnexion'),
              ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.forced) ...[
                    AppCard(
                      color: AppColors.primarySoft,
                      shadow: false,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.shield_rounded, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Vous utilisez encore le mot de passe par défaut. '
                              'Pour protéger votre compte et les données des membres, '
                              'choisissez un mot de passe personnel avant de continuer.',
                              style: AppTheme.font(size: 13, color: AppColors.ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (_askCurrent) ...[
                    _field(
                      controller: _currentController,
                      label: 'Mot de passe actuel',
                      icon: Icons.lock_outline_rounded,
                      validator: (v) =>
                          (v ?? '').isEmpty ? 'Entrez votre mot de passe actuel.' : null,
                    ),
                    const SizedBox(height: 14),
                  ],
                  _field(
                    controller: _newController,
                    label: 'Nouveau mot de passe',
                    icon: Icons.password_rounded,
                    validator: _validateNew,
                    helper: '8 caractères minimum, avec au moins une lettre et un chiffre.',
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _newController,
                    builder: (context, value, _) => _StrengthMeter(
                      strength: _PasswordStrength.evaluate(value.text),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _field(
                    controller: _confirmController,
                    label: 'Confirmer le mot de passe',
                    icon: Icons.check_circle_outline_rounded,
                    validator: (v) =>
                        v != _newController.text ? 'Les mots de passe ne correspondent pas.' : null,
                    last: true,
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setState(() => _showPasswords = !_showPasswords),
                      icon: Icon(_showPasswords ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                      label: Text(_showPasswords ? 'Masquer' : 'Afficher les mots de passe'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: widget.forced ? 'Enregistrer et continuer' : 'Modifier le mot de passe',
                    icon: Icons.check_rounded,
                    loading: _isLoading,
                    onPressed: _isLoading ? null : _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required FormFieldValidator<String> validator,
    String? helper,
    bool last = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !_showPasswords,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      onFieldSubmitted: last ? (_) => _submit() : null,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, size: 22),
        labelText: label,
        helperText: helper,
        helperMaxLines: 2,
        fillColor: AppColors.fill,
      ),
    );
  }
}

/// Évaluation de la robustesse d'un mot de passe (indicatif, côté app).
class _PasswordStrength {
  /// 0 = Faible, 1 = Moyen, 2 = Bon, 3 = Fort, 4 = Très fort.
  final int level;
  final String label;
  final Color color;
  final String? tip;

  const _PasswordStrength(this.level, this.label, this.color, this.tip);

  static const _labels = ['Faible', 'Moyen', 'Bon', 'Fort', 'Très fort'];
  static const _colors = [
    AppColors.danger,
    AppColors.warning,
    AppColors.info,
    AppColors.success,
    Color(0xFF0E7A3E),
  ];
  static const _common = ['password', '12345678', 'azerty123', 'motdepasse', 'password1'];

  static _PasswordStrength? evaluate(String v) {
    if (v.isEmpty) return null;

    final hasLower = RegExp(r'[a-z]').hasMatch(v);
    final hasUpper = RegExp(r'[A-Z]').hasMatch(v);
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(v);
    final hasDigit = RegExp(r'[0-9]').hasMatch(v);
    final hasSymbol = RegExp(r'[^A-Za-z0-9]').hasMatch(v);

    // Règles minimales non respectées : toujours « Faible ».
    if (v.length < 8) return _make(0, 'Ajoutez des caractères (8 minimum).');
    if (!hasLetter) return _make(0, 'Ajoutez au moins une lettre.');
    if (!hasDigit) return _make(0, 'Ajoutez au moins un chiffre.');
    if (_common.contains(v.toLowerCase())) return _make(0, 'Ce mot de passe est trop courant.');

    var score = 1; // règles minimales respectées → Moyen
    if (hasLower && hasUpper) score++;
    if (hasSymbol) score++;
    if (v.length >= 12) score++;
    if (v.length >= 16) score++;
    // Pénalité : même caractère répété 4 fois ou plus (ex. « aaaa », « 1111 »).
    if (RegExp(r'(.)\1{3,}').hasMatch(v)) score--;
    score = score.clamp(1, 4);

    String? tip;
    if (score < 4) {
      if (!(hasLower && hasUpper)) {
        tip = 'Astuce : mélangez majuscules et minuscules.';
      } else if (!hasSymbol) {
        tip = 'Astuce : ajoutez un caractère spécial (@, #, !, …).';
      } else if (v.length < 12) {
        tip = 'Astuce : 12 caractères ou plus le rendent encore plus sûr.';
      } else {
        tip = 'Astuce : allongez-le pour le rendre encore plus sûr.';
      }
    }
    return _make(score, tip);
  }

  static _PasswordStrength _make(int level, String? tip) =>
      _PasswordStrength(level, _labels[level], _colors[level], tip);
}

/// Barre de force du mot de passe : 4 segments + libellé + conseil.
class _StrengthMeter extends StatelessWidget {
  final _PasswordStrength? strength;

  const _StrengthMeter({required this.strength});

  @override
  Widget build(BuildContext context) {
    final s = strength;
    if (s == null) return const SizedBox.shrink();
    // « Faible » allume 1 segment, « Très fort » les 4.
    final filled = s.level == 0 ? 1 : s.level;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < filled ? s.color : AppColors.border,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Sécurité : ',
                  style: AppTheme.font(size: 12.5, color: AppColors.body),
                ),
                TextSpan(
                  text: s.label,
                  style: AppTheme.font(size: 12.5, weight: FontWeight.w800, color: s.color),
                ),
              ],
            ),
          ),
          if (s.tip != null) ...[
            const SizedBox(height: 2),
            Text(s.tip!, style: AppTheme.font(size: 12, color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}

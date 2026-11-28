import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../widgets/ui/ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key, required Null Function() onLoginTap}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _matriculeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  final AuthentificationController _authentificationController = Get.put(AuthentificationController());

  bool _isLoading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _matriculeController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await _authentificationController.login(
        matricule: _matriculeController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } catch (e) {
      AppFeedback.error('Échec de la connexion : ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          child: Column(
            children: [
              // ── Hero ───────────────────────────────────────────
              SizedBox(
                height: size.height * 0.42,
                child: const _LoginHero(),
              ),

              // ── Formulaire ─────────────────────────────────────
              Transform.translate(
                offset: const Offset(0, -48),
                child: FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryDeep.withOpacity(0.10),
                          blurRadius: 40,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Connexion',
                            style: AppTheme.font(size: 26, weight: FontWeight.w800, letterSpacing: -0.6),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Accédez à votre espace membre 3AV',
                            style: AppTheme.font(size: 14, color: AppColors.body, weight: FontWeight.w400),
                          ),
                          const SizedBox(height: 28),
                          _label('Matricule'),
                          TextFormField(
                            controller: _matriculeController,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.characters,
                            onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                            style: AppTheme.font(size: 15, weight: FontWeight.w600),
                            decoration: const InputDecoration(
                              hintText: 'Ex : 123456A',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Veuillez saisir votre matricule' : null,
                          ),
                          const SizedBox(height: 18),
                          _label('Mot de passe'),
                          TextFormField(
                            controller: _passwordController,
                            focusNode: _passwordFocus,
                            obscureText: _obscure,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            style: AppTheme.font(size: 15, weight: FontWeight.w600),
                            decoration: InputDecoration(
                              hintText: '••••••••',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                tooltip: _obscure ? 'Afficher' : 'Masquer',
                                icon: Icon(
                                  _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                ),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Veuillez saisir votre mot de passe' : null,
                          ),
                          const SizedBox(height: 28),
                          PrimaryButton(
                            label: 'Se connecter',
                            icon: Icons.arrow_forward_rounded,
                            loading: _isLoading,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              FadeIn(
                delay: const Duration(milliseconds: 500),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.verified_user_outlined, size: 16, color: AppColors.muted),
                      const SizedBox(width: 6),
                      Text(
                        'Connexion sécurisée',
                        style: AppTheme.font(size: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(text, style: AppTheme.font(size: 13, weight: FontWeight.w700, color: AppColors.body)),
      );
}

class _LoginHero extends StatelessWidget {
  const _LoginHero();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -60,
              child: _ring(240, 0.08),
            ),
            Positioned(
              bottom: -40,
              left: -70,
              child: _ring(200, 0.06),
            ),
            const Positioned(top: 120, left: 40, child: _Dot(color: AppColors.accent, size: 10)),
            const Positioned(top: 90, right: 56, child: _Dot(color: Color(0xFF34C779), size: 8)),
            SafeArea(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ZoomIn(
                      duration: const Duration(milliseconds: 600),
                      child: Container(
                        width: 104,
                        height: 104,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 30,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: Image.asset('images/logo.jpg', fit: BoxFit.cover),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FadeInDown(
                      delay: const Duration(milliseconds: 150),
                      child: Text(
                        'Bienvenue sur 3AV',
                        style: AppTheme.font(
                          size: 24,
                          weight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FadeInDown(
                      delay: const Duration(milliseconds: 250),
                      child: Text(
                        'Solidarité · Entraide · Proximité',
                        style: AppTheme.font(size: 13, color: Colors.white.withOpacity(0.75)),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ring(double size, double opacity) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(opacity * 1.5), width: 28),
        ),
      );
}

class _Dot extends StatelessWidget {
  final Color color;
  final double size;
  const _Dot({required this.color, required this.size});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

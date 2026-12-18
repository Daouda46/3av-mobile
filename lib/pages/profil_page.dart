import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/finance_controller.dart';
import '../widgets/ui/ui.dart';
import 'edit_profile_screen.dart';

class MyProfileScreen extends StatelessWidget {
  static String routeName = 'MyProfileScreen';

  final AuthentificationController _authentificationController = Get.find<AuthentificationController>();

  final FinanceController _financeController = Get.put(FinanceController());

  MyProfileScreen({super.key}) {
    // Liste des localités pour afficher le libellé à partir de localite_id.
    if (_financeController.localites.isEmpty) {
      Future.microtask(_financeController.getListeLocalite);
    }
  }

  String _v(String? value) => (value == null || value.trim().isEmpty) ? 'Non renseigné' : value;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Obx(() {
          final user = _authentificationController.user.value;
          final fullName = '${user?.nom ?? ''} ${user?.prenom ?? ''}'.trim();
          // Service renvoyé avec l'utilisateur, sinon retrouvé via service_id
          // dans la liste des services déjà chargée.
          final service = user?.service ??
              _authentificationController.listeService
                  .firstWhereOrNull((s) => s.id == user?.service_id);

          final localiteId = user?.localite_id;
          final localite = _financeController.localites
              .firstWhereOrNull((l) => l.id == localiteId);

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHero(context, user, fullName)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Transform.translate(
                      offset: const Offset(0, -30),
                      child: _buildQuickFacts(user),
                    ),
                    _section('Coordonnées', [
                      InfoTile(icon: Icons.mail_outline_rounded, label: 'Email', value: _v(user?.email)),
                      InfoTile(
                        icon: Icons.phone_outlined,
                        label: 'Téléphone',
                        value: _v(user?.telephone),
                        color: AppColors.success,
                      ),
                    ]),
                    const SizedBox(height: 16),
                    _section('Carrière', [
                      InfoTile(
                        icon: Icons.apartment_rounded,
                        label: 'Service',
                        value: _v(service?.libelle),
                        color: AppColors.primary,
                        maxLines: null,
                      ),
                      if ((service?.structureController ?? '').trim().isNotEmpty)
                        InfoTile(
                          icon: Icons.account_balance_outlined,
                          label: 'Structure',
                          value: service!.structureController!,
                          color: AppColors.success,
                          maxLines: null,
                        ),
                      InfoTile(
                        icon: Icons.location_on_outlined,
                        label: 'Localité',
                        value: _v(localite?.libelle),
                        color: const Color(0xFFDC2626),
                        maxLines: null,
                      ),
                      InfoTile(icon: Icons.work_outline_rounded, label: 'Fonction', value: _v(user?.fonction), color: AppColors.accent),
                      InfoTile(icon: Icons.business_center_outlined, label: 'Emploi', value: _v(user?.emploi), color: const Color(0xFF7C3AED)),
                      InfoTile(icon: Icons.military_tech_outlined, label: 'Grade', value: _v(user?.grade), color: const Color(0xFF0891B2)),
                    ]),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      label: const Text('Modifier mes informations'),
                    ),
                  ]),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHero(BuildContext context, dynamic user, String fullName) {
    return GradientHeader(
      title: 'Mon profil',
      showBack: true,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 56),
      actions: [
        HeaderIconButton(
          icon: Icons.edit_rounded,
          tooltip: 'Modifier',
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const EditProfileScreen()),
          ),
        ),
      ],
      bottom: Center(
        child: Column(
          children: [
            Hero(
              tag: 'my-avatar',
              child: AppAvatar(
                name: fullName.isEmpty ? 'Membre' : fullName,
                image: user?.image,
                size: 108,
                ringWidth: 4,
                ringColor: Colors.white.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              fullName.isEmpty ? 'Utilisateur' : fullName,
              textAlign: TextAlign.center,
              style: AppTheme.font(size: 22, weight: FontWeight.w800, color: Colors.white),
            ),
            const SizedBox(height: 8),
            StatusChip(
              label: (user?.fonction ?? '').isEmpty ? 'Membre 3AV' : user!.fonction!,
              icon: Icons.verified_rounded,
              onDark: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickFacts(dynamic user) {
    Widget fact(IconData icon, String label, String value, Color color) => Expanded(
          child: Column(
            children: [
              IconBadge(icon: icon, color: color, size: 40, radius: 12),
              const SizedBox(height: 8),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.font(size: 14, weight: FontWeight.w800),
              ),
              Text(label, style: AppTheme.font(size: 11, color: AppColors.muted)),
            ],
          ),
        );

    String short(String? v) => (v == null || v.isEmpty) ? '—' : v;

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        children: [
          fact(Icons.badge_outlined, 'Matricule', short(user?.matricule), AppColors.primary),
          Container(width: 1, height: 48, color: AppColors.border),
          fact(Icons.military_tech_outlined, 'Grade', short(user?.grade), AppColors.accent),
          Container(width: 1, height: 48, color: AppColors.border),
          fact(Icons.layers_outlined, 'Section', short(user?.section), AppColors.success),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> tiles) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTheme.font(size: 16, weight: FontWeight.w800)),
          const SizedBox(height: 6),
          ...tiles,
        ],
      ),
    );
  }
}

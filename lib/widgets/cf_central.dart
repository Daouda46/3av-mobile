import 'package:catalogue_3av/pages/membre_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import 'membre_service.dart';
import 'ui/ui.dart';

class CfCentral extends StatefulWidget {
  final int localite;
  final String searchTerm;
  final VoidCallback? onClearSearch;

  const CfCentral({
    super.key,
    required this.localite,
    this.searchTerm = '',
    this.onClearSearch,
  });

  @override
  State<CfCentral> createState() => _CfCentralState();
}

class _CfCentralState extends State<CfCentral> {
  final AuthentificationController _authController = Get.find<AuthentificationController>();

  @override
  void initState() {
    super.initState();
    _authController.getListeService();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Obx(() {
        final searchLower = widget.searchTerm.toLowerCase().trim();
        final filteredCFs = _authController.listeService.where((cf) {
          if (cf.localite != widget.localite) return false;
          if (searchLower.isEmpty) return true;
          return cf.libelle.toLowerCase().contains(searchLower) ||
              (cf.structureController?.toLowerCase().contains(searchLower) ?? false);
        }).toList();

        if (_authController.isLoading.value && filteredCFs.isEmpty) {
          return const SkeletonList(count: 4, padding: EdgeInsets.zero, scrollable: false);
        }

        if (filteredCFs.isEmpty) {
          return widget.searchTerm.isNotEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Aucun résultat',
                  message: 'Rien ne correspond à « ${widget.searchTerm} » dans cette catégorie.',
                  actionLabel: 'Effacer la recherche',
                  actionIcon: Icons.close_rounded,
                  onAction: widget.onClearSearch,
                )
              : const EmptyState(
                  icon: Icons.apartment_rounded,
                  title: 'Aucun service',
                  message: "Aucun service n'est encore rattaché à cette localité.",
                );
        }

        final personnel = _authController.listePersonnel;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: '${filteredCFs.length} service${filteredCFs.length > 1 ? 's' : ''}',
              subtitle: widget.searchTerm.isEmpty ? 'Touchez un service pour voir ses membres' : 'Résultats filtrés',
              actionLabel: 'Tous les membres',
              onAction: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MembreDetail()),
              ),
              padding: const EdgeInsets.only(bottom: 14, top: 4),
            ),
            AnimationLimiter(
              child: Column(
                children: AnimationConfiguration.toStaggeredList(
                  duration: const Duration(milliseconds: 420),
                  childAnimationBuilder: (child) => SlideAnimation(
                    verticalOffset: 40,
                    child: FadeInAnimation(child: child),
                  ),
                  children: filteredCFs.map((cf) {
                    final count = personnel.where((p) => p.serviceId == cf.id).length;
                    return _ServiceCard(
                      cf: cf,
                      memberCount: count,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MembreService(serviceId: cf.id, service: cf.libelle),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final dynamic cf;
  final int memberCount;
  final VoidCallback onTap;

  const _ServiceCard({required this.cf, required this.memberCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color color = AppColors.fromHex(cf.couleur);
    final String? structure = cf.structureController;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Liseré couleur du service
              Container(
                width: 6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [color, AppColors.darken(color, 0.15)],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [color, AppColors.darken(color, 0.2)]),
                        ),
                        child: AppAvatar(
                          name: cf.libelle,
                          image: cf.image,
                          size: 54,
                          ringWidth: 2,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cf.libelle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.font(size: 15, weight: FontWeight.w700, letterSpacing: -0.2),
                            ),
                            if (structure != null && structure.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: Icon(Icons.apartment_rounded, size: 13, color: AppColors.muted),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    // Libellé complet, sur plusieurs lignes si nécessaire.
                                    child: Text(
                                      structure,
                                      softWrap: true,
                                      style: AppTheme.font(size: 12, color: AppColors.body).copyWith(height: 1.35),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 8),
                            StatusChip(
                              label: memberCount == 0
                                  ? 'Voir les membres'
                                  : '$memberCount membre${memberCount > 1 ? 's' : ''}',
                              icon: Icons.people_alt_rounded,
                              color: color,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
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
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import '../controllers/auth_controller.dart';
import '../pages/profil_page.dart';
import '../widgets/cf_central.dart';
import '../widgets/ui/ui.dart';

class ServiceScreem extends StatefulWidget {
  const ServiceScreem({super.key});

  @override
  State<ServiceScreem> createState() => _ServiceScreemState();
}

class _ServiceScreemState extends State<ServiceScreem> {
  int _buttonIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  final AuthentificationController _authController = Get.put(AuthentificationController());

  static const _tabs = [
    (label: 'Central', icon: Icons.account_balance_rounded),
    (label: 'Local', icon: Icons.location_city_rounded),
    (label: 'Sous-Direction', icon: Icons.hub_rounded),
    (label: 'Diaspora', icon: Icons.public_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _reloadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reloadData() async {
    await _authController.getListeService();
    await _authController.getListePersonnel();
    if (mounted) setState(() {});
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Bonjour';
    if (h < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _reloadData,
        edgeOffset: 120,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildStats()),
            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedFilters(
                child: _buildFilters(),
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                child: CfCentral(
                  key: ValueKey(_buttonIndex),
                  localite: _buttonIndex,
                  searchTerm: _searchController.text,
                  onClearSearch: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  // ── En-tête ────────────────────────────────────────────────
  Widget _buildHeader() {
    return Obx(() {
      final user = _authController.user.value;
      final prenom = (user?.prenom ?? '').trim();
      final displayName = prenom.isNotEmpty ? prenom.split(' ').first : (user?.nom ?? 'Membre');

      return GradientHeader(
        eyebrow: '$_greeting 👋',
        title: displayName,
        subtitle: 'Annuaire des contrôleurs financiers',
        leading: GestureDetector(
          onTap: () => PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: MyProfileScreen(),
            withNavBar: false,
          ),
          child: AppAvatar(
            name: '${user?.nom ?? ''} ${user?.prenom ?? ''}',
            image: user?.image,
            size: 52,
            ringWidth: 2.5,
            ringColor: Colors.white.withOpacity(0.5),
          ),
        ),
        actions: [
          HeaderIconButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Actualiser',
            onTap: _reloadData,
          ),
        ],
        bottom: HeaderSearchField(
          controller: _searchController,
          hint: 'Rechercher un service, une structure…',
          onChanged: (_) => setState(() {}),
        ),
      );
    });
  }

  // ── Chiffres clés ──────────────────────────────────────────
  Widget _buildStats() {
    return Obx(() {
      final services = _authController.listeService.length;
      final membres = _authController.listePersonnel.length;
      final localites = _authController.listeService.map((s) => s.localite).toSet().length;

      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
        child: Row(
          children: [
            Expanded(child: _statTile(Icons.apartment_rounded, '$services', 'Services', AppColors.primary)),
            const SizedBox(width: 12),
            Expanded(child: _statTile(Icons.groups_rounded, '$membres', 'Membres', AppColors.accent)),
            const SizedBox(width: 12),
            Expanded(child: _statTile(Icons.map_rounded, '$localites', 'Zones', AppColors.success)),
          ],
        ),
      );
    });
  }

  Widget _statTile(IconData icon, String value, String label, Color color) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      radius: 18,
      child: Row(
        children: [
          IconBadge(icon: icon, color: color, size: 36, radius: 11),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(value, style: AppTheme.font(size: 18, weight: FontWeight.w800)),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.font(size: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Filtres par localité ───────────────────────────────────
  Widget _buildFilters() {
    return Obx(() {
      final query = _searchController.text.toLowerCase().trim();
      // Même filtre que la liste (CfCentral) : nom du service ou structure.
      final all = _authController.listeService.where((cf) {
        if (query.isEmpty) return true;
        return cf.libelle.toLowerCase().contains(query) ||
            (cf.structureController?.toLowerCase().contains(query) ?? false);
      }).toList();
      return Container(
        color: AppColors.background,
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: List.generate(_tabs.length, (i) {
              final selected = _buttonIndex == i;
              final count = all.where((s) => s.localite == i).length;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => setState(() => _buttonIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: selected ? AppColors.primaryGradient : null,
                      color: selected ? null : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: selected ? Colors.transparent : AppColors.border),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.3),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(_tabs[i].icon, size: 18, color: selected ? Colors.white : AppColors.body),
                        const SizedBox(width: 8),
                        Text(
                          _tabs[i].label,
                          style: AppTheme.font(
                            size: 14,
                            weight: FontWeight.w700,
                            color: selected ? Colors.white : AppColors.ink,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: selected ? Colors.white.withOpacity(0.22) : AppColors.fill,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$count',
                            style: AppTheme.font(
                              size: 11,
                              weight: FontWeight.w800,
                              color: selected ? Colors.white : AppColors.body,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      );
    });
  }
}

class _PinnedFilters extends SliverPersistentHeaderDelegate {
  final Widget child;
  _PinnedFilters({required this.child});

  static const double _height = 68;

  @override
  double get minExtent => _height;
  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: overlapsContent || shrinkOffset > 0
            ? [BoxShadow(color: AppColors.primaryDeep.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))]
            : null,
      ),
      child: SizedBox.expand(child: child),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedFilters oldDelegate) => true;
}

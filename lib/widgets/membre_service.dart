import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/auth_controller.dart';
import '../model/personnel.dart';
import '../sreems/contact_user.dart';
import 'ui/ui.dart';

class MembreService extends StatefulWidget {
  final int serviceId;
  final String service;
  const MembreService({
    super.key,
    required this.serviceId,
    required this.service,
  });

  @override
  State<MembreService> createState() => _MembreServiceState();
}

class _MembreServiceState extends State<MembreService> {
  final AuthentificationController _authentificationController = Get.find<AuthentificationController>();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authentificationController.getListePersonnel();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PersonnelModel> getFilteredPersonnel() {
    final searchTerm = _searchController.text.toLowerCase().trim();
    return _authentificationController.listePersonnel.where((p) {
      if (p.serviceId != widget.serviceId) return false;
      if (searchTerm.isEmpty) return true;
      return p.nom.toLowerCase().contains(searchTerm) ||
          p.prenom.toLowerCase().contains(searchTerm) ||
          (p.telephone?.contains(searchTerm) ?? false);
    }).toList();
  }

  Future<void> _reloadPersonnel() => _authentificationController.getListePersonnel();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Obx(() {
            final count = getFilteredPersonnel().length;
            return GradientHeader(
              showBack: true,
              eyebrow: 'Service',
              title: widget.service,
              subtitle: '$count membre${count > 1 ? 's' : ''}',
              actions: [
                HeaderIconButton(icon: Icons.refresh_rounded, tooltip: 'Actualiser', onTap: _reloadPersonnel),
              ],
              bottom: HeaderSearchField(
                controller: _searchController,
                hint: 'Rechercher un membre…',
                onChanged: (_) => setState(() {}),
              ),
            );
          }),
          Expanded(
            child: Obx(() {
              final filteredList = getFilteredPersonnel();

              if (_authentificationController.isLoading.value && filteredList.isEmpty) {
                return const SkeletonList(count: 6, itemHeight: 84);
              }

              if (filteredList.isEmpty) {
                return EmptyState(
                  icon: _searchController.text.isEmpty ? Icons.people_outline_rounded : Icons.search_off_rounded,
                  title: _searchController.text.isEmpty ? 'Aucun membre' : 'Aucun résultat',
                  message: _searchController.text.isEmpty
                      ? "Aucun membre n'est rattaché à ce service pour le moment."
                      : 'Aucun membre ne correspond à « ${_searchController.text} ».',
                );
              }

              return RefreshIndicator(
                onRefresh: _reloadPersonnel,
                child: AnimationLimiter(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    itemCount: filteredList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 380),
                      child: SlideAnimation(
                        verticalOffset: 30,
                        child: FadeInAnimation(child: _MemberCard(user: filteredList[index])),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final PersonnelModel user;
  const _MemberCard({required this.user});

  Future<void> _call() async {
    final phone = user.telephone;
    if (phone == null || phone.isEmpty) return;
    final uri = Uri.parse('tel:${phone.replaceAll(RegExp(r'[^0-9+]'), '')}');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.fromHex(user.couleur);
    final hasPhone = (user.telephone ?? '').isNotEmpty;

    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ContactUser(user: user)),
      ),
      child: Row(
        children: [
          AppAvatar(name: '${user.nom} ${user.prenom}', image: user.image, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${user.nom} ${user.prenom}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.font(size: 15, weight: FontWeight.w700),
                ),
                if ((user.fonction ?? '').isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    user.fonction!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.font(size: 12, weight: FontWeight.w600, color: color),
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 13, color: AppColors.muted),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        hasPhone ? user.telephone! : 'Non renseigné',
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.font(size: 12, color: AppColors.body),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (hasPhone)
            IconButton.filledTonal(
              onPressed: _call,
              tooltip: 'Appeler',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.successSoft,
                foregroundColor: AppColors.success,
              ),
              icon: const Icon(Icons.call_rounded, size: 20),
            )
          else
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}

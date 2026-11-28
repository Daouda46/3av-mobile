import 'package:catalogue_3av/theme/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/constants.dart';
import '../model/personnel.dart';

class ContactUser extends StatelessWidget {
  final PersonnelModel user;
  const ContactUser({super.key, required this.user});

  Color _serviceColor() {
    try {
      final hex = user.couleur ?? '#6C63FF';
      return Color(int.parse(hex.replaceFirst('#', '0xff')));
    } catch (_) {
      return AppColors.primary;
    }
  }

  String _getInitials() {
    final nom = user.nom ?? '';
    final prenom = user.prenom ?? '';
    if (nom.isEmpty && prenom.isEmpty) return '?';
    return '${nom.isNotEmpty ? nom[0] : ''}${prenom.isNotEmpty ? prenom[0] : ''}'.toUpperCase();
  }

  Future<void> _launchPhone(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    final url = 'tel:$phone';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  Future<void> _launchEmail(String? email) async {
    if (email == null || email.isEmpty) return;
    final url = 'mailto:$email';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  Future<void> _launchWhatsApp(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    final url = 'https://wa.me/${phone.replaceAll(' ', '')}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    final serviceColor = _serviceColor();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // ===== SLIVER APP BAR =====
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              stretch: true,
              backgroundColor: serviceColor,
              elevation: 0,
              leading: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                  splashRadius: 24,
                ),
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onPressed: () => _showBottomSheet(context, serviceColor),
                    splashRadius: 24,
                  ),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                centerTitle: true,
                titlePadding: const EdgeInsets.all(0),
                background: Container(
                  padding: const EdgeInsets.only(bottom: 40),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        serviceColor,
                        serviceColor.withOpacity(0.8),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Avatar
                      Hero(
                        tag: 'avatar_${user.id}',
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.4),
                              width: 4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            image: (user.image != null && user.image!.isNotEmpty && user.image != 'default.png')
                                ? DecorationImage(
                                    image: NetworkImage('$imageUrl/${user.image}'),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: (user.image == null || user.image!.isEmpty || user.image == 'default.png')
                              ? Center(
                                  child: Text(
                                    _getInitials(),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Nom
                      Text(
                        '${user.nom} ${user.prenom}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Fonction
                       if (user.fonction != null && user.fonction!.isNotEmpty)
                         Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            user.fonction!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      // // Matricule
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.badge_rounded,
                              size: 14,
                              color: Colors.white.withOpacity(0.7),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Matricule: ${user.matricule ?? 'N/A'}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ];
        },
        // ===== BODY =====
        body: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0A0A0A) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildQuickActions(context, serviceColor),
                const SizedBox(height: 24),
                _buildInfoCard(isDark),
                const SizedBox(height: 20),
                _buildBadges(isDark),
                const SizedBox(height: 24),
                _buildAdditionalInfo(isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===== QUICK ACTIONS =====
  Widget _buildQuickActions(BuildContext context, Color serviceColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: serviceColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: serviceColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _actionButton(
            icon: Icons.phone_rounded,
            label: 'Appeler',
            color: serviceColor,
            onTap: () => _launchPhone(user.telephone),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.grey.shade200,
          ),
          _actionButton(
            icon: Icons.message_rounded,
            label: 'WhatsApp',
            color: Colors.green.shade600,
            onTap: () => {},
            // onTap: () => _launchWhatsApp(user.telephone),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.grey.shade200,
          ),
          _actionButton(
            icon: Icons.email_rounded,
            label: 'E-mail',
            color: Colors.red.shade400,
            onTap: () => {},
            // onTap: () => _launchEmail(user.email),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== INFO CARD =====
  Widget _buildInfoCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade100,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.3) : Colors.grey.shade100.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_rounded,
                color: isDark ? Colors.grey.shade400 : AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Informations',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _infoTile(
            icon: Icons.phone_rounded,
            title: 'Téléphone',
            value: user.telephone ?? 'Non renseigné',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _infoTile(
            icon: Icons.email_rounded,
            title: 'E-mail',
            value: user.email ?? 'Non renseigné',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _infoTile(
            icon: Icons.work_rounded,
            title: 'Fonction',
            value: user.fonction ?? 'N/R',
            isDark: isDark,
          ),
          // if (user.emploi != null && user.emploi!.isNotEmpty) ...[
          //   const SizedBox(height: 12),
          //   _infoTile(
          //     icon: Icons.business_center_rounded,
          //     title: 'Emploi',
          //     value: user.emploi!,
          //     isDark: isDark,
          //   ),
          // ],
          // if (user.grade != null && user.grade!.isNotEmpty) ...[
          //   const SizedBox(height: 12),
          //   _infoTile(
          //     icon: Icons.star_rounded,
          //     title: 'Grade',
          //     value: user.grade!,
          //     isDark: isDark,
          //   ),
          // ],
        
          if (user.libelleRole != null && user.libelleRole!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _infoTile(
              icon: Icons.verified_rounded,
              title: 'Rôle',
              value: user.libelleRole!,
              isDark: isDark,
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String title,
    required String value,
    required bool isDark,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2A2A2A) : AppColors.fill,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: isDark ? Colors.grey.shade400 : AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.ink,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===== BADGES =====
  Widget _buildBadges(bool isDark) {
    final badges = <Map<String, dynamic>>[];
    
    badges.add({
      'icon': Icons.badge_rounded,
      'label': 'Matricule',
      'value': user.matricule?.toString() ?? 'N/A',
    });
    
    if (user.libelleRole != null && user.libelleRole!.isNotEmpty) {
      badges.add({
        'icon': Icons.verified_rounded,
        'label': 'Rôle',
        'value': user.libelleRole!,
      });
    }

    badges.add({
      'icon': Icons.circle_rounded,
      'label': 'Statut',
      'value': 'Actif',
      'color': Colors.green,
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: badges.map((badge) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                badge['icon'],
                size: 20,
                color: badge['color'] ?? (isDark ? Colors.grey.shade400 : AppColors.primary),
              ),
              const SizedBox(height: 4),
              Text(
                badge['value'],
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.ink,
                ),
              ),
              Text(
                badge['label'],
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ===== ADDITIONAL INFO SECTION =====
  Widget _buildAdditionalInfo(bool isDark) {
    final List<Map<String, String>> additionalInfo = [];
    
    if (user.email != null && user.email!.isNotEmpty) {
      additionalInfo.add({
        'icon': '📧',
        'title': 'Email professionnel',
        'value': user.email!,
      });
    }
    
    if (user.telephone != null && user.telephone!.isNotEmpty) {
      additionalInfo.add({
        'icon': '📱',
        'title': 'Mobile',
        'value': user.telephone!,
      });
    }

    if (additionalInfo.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.star_rounded,
                size: 20,
                color: isDark ? Colors.grey.shade400 : AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Informations supplémentaires',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...additionalInfo.map((info) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Text(
                  info['icon'] ?? '•',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        info['title'] ?? '',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                        ),
                      ),
                      Text(
                        info['value'] ?? '',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }

  // ===== BOTTOM SHEET =====
  void _showBottomSheet(BuildContext context, Color serviceColor) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              _bottomSheetItem(
                icon: Icons.phone_rounded,
                label: 'Appeler',
                onTap: () {
                  Navigator.pop(context);
                  _launchPhone(user.telephone);
                },
                color: Colors.green,
              ),
              _bottomSheetItem(
                icon: Icons.message_rounded,
                label: 'WhatsApp',
                onTap: () {
                  Navigator.pop(context);
                  _launchWhatsApp(user.telephone);
                },
                color: Colors.green.shade700,
              ),
              _bottomSheetItem(
                icon: Icons.email_rounded,
                label: 'Envoyer un e-mail',
                onTap: () {
                  Navigator.pop(context);
                  _launchEmail(user.email);
                },
                color: Colors.red,
              ),
              _bottomSheetItem(
                icon: Icons.share_rounded,
                label: 'Partager le contact',
                onTap: () {
                  Navigator.pop(context);
                  _showShareDialog(context);
                },
                color: AppColors.primary,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomSheetItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.blue,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.ink,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: Colors.grey.shade400,
      ),
      onTap: onTap,
    );
  }

  // ===== SHARE DIALOG =====
  void _showShareDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.share_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              'Partager',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          'Partager le contact de ${user.prenom} ${user.nom} ?',
          style: GoogleFonts.plusJakartaSans(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Annuler',
              style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade600),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Contact partagé !'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            child: Text(
              'Partager',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:catalogue_3av/pages/connected_users_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import '../widgets/ui/ui.dart';
import '../controllers/auth_controller.dart';
import '../pages/edit_password.dart';
import '../pages/edit_profile_screen.dart';
import '../pages/prestation.dart';
import '../pages/profil_page.dart';
import '../pages/suivi_de_pret.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with SingleTickerProviderStateMixin {
  final AuthentificationController _authentificationController = Get.find<AuthentificationController>();
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const isDark = false;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildProfileHeader()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              sliver: SliverToBoxAdapter(
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Mes services', isDark),
                      const SizedBox(height: 12),
                      _buildNavigationSection(isDark),
                      const SizedBox(height: 28),
                      _buildSectionTitle('Compte', isDark),
                      const SizedBox(height: 12),
                      _buildAccountSection(isDark),
                      const SizedBox(height: 32),
                      Center(
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset('images/logo.jpg', width: 40, height: 40, fit: BoxFit.cover),
                            ),
                            const SizedBox(height: 8),
                            Text('Amicale 3AV · Version 1.0.0',
                                style: AppTheme.font(size: 12, color: AppColors.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== EN-TÊTE PROFIL =====
  Widget _buildProfileHeader() {
    return Obx(() {
      final user = _authentificationController.user.value;
      final fullName = '${user?.nom ?? ''} ${user?.prenom ?? ''}'.trim();

      return GradientHeader(
        title: 'Mon compte',
        subtitle: 'Gérez votre profil et vos services',
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        bottom: Column(
          children: [
            Row(
              children: [
                AppAvatar(
                  name: fullName.isEmpty ? 'Membre' : fullName,
                  image: user?.image,
                  size: 68,
                  ringWidth: 3,
                  ringColor: Colors.white.withOpacity(0.55),
                  online: true,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName.isEmpty ? 'Utilisateur' : fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.font(size: 18, weight: FontWeight.w800, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? 'Email non renseigné',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.font(size: 13, color: Colors.white.withOpacity(0.75)),
                      ),
                      const SizedBox(height: 8),
                      StatusChip(
                        label: user?.matricule != null ? 'Mat. ${user!.matricule}' : 'Membre actif',
                        icon: Icons.verified_rounded,
                        onDark: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _buildProfileAction(
                    icon: Icons.person_rounded,
                    label: 'Voir mon profil',
                    filled: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => MyProfileScreen()),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildProfileAction(
                    icon: Icons.edit_rounded,
                    label: 'Modifier',
                    filled: false,
                    onTap: () => Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // ===== SECTION TITLE =====
  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: AppTheme.font(size: 12, weight: FontWeight.w800, color: AppColors.muted, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildProfileAction({
    required IconData icon,
    required String label,
    required bool filled,
    required VoidCallback onTap,
  }) {
    return Material(
      color: filled ? Colors.white : Colors.white.withOpacity(0.14),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: filled ? AppColors.primary : Colors.white),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTheme.font(
                  size: 13,
                  weight: FontWeight.w700,
                  color: filled ? AppColors.primary : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== NAVIGATION SECTION =====
  Widget _buildNavigationSection(bool isDark) {
    final items = [
      {
        'icon': Icons.edit_rounded,
        'title': 'Modifier mot de passe',
        'color': AppColors.primary,
        'onTap': () {
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: const ChangePasswordPage(),
            withNavBar: true,
            pageTransitionAnimation: PageTransitionAnimation.cupertino,
          );
        },
      },
      {
        'icon': Icons.account_balance_wallet_rounded,
        'title': 'Prestations',
        'color': AppColors.accent,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PrestationsScreen(),
            ),
          );
        },
      },
      {
        'icon': Icons.timeline_rounded,
        'title': 'Suivre mon prêt',
        'color': Colors.teal.shade400,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SuiviPretsPage(),
            ),
          );
        },
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark 
              ? Colors.black.withOpacity(0.2) 
              : AppColors.primary.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              _buildNavTile(
                icon: item['icon'] as IconData,
                title: item['title'] as String,
                color: item['color'] as Color,
                onTap: item['onTap'] as VoidCallback,
                isDark: isDark,
              ),
              if (index < items.length - 1) _buildDivider(isDark),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNavTile({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : AppColors.ink,
          letterSpacing: -0.3,
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : AppColors.fill,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.chevron_right_rounded,
          size: 18,
          color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
        ),
      ),
    );
  }

  // ===== ACCOUNT SECTION =====
  Widget _buildAccountSection(bool isDark) {
    final items = [
      {
        'icon': Icons.wifi_tethering_rounded,
        'title': 'Utilisateurs connectés',
        'color': AppColors.success,
        'onTap': () => Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(builder: (_) => const ConnectedUsersPage()),
            ),
      },
      {
        'icon': Icons.help_outline_rounded,
        'title': 'Charte 3AV',
        'color': Colors.blueGrey.shade400,
        'onTap': () {
          // Ouvrir charte
          _showCharteDialog(context, isDark);
        },
      },
      {
        'icon': Icons.logout_rounded,
        'title': 'Déconnexion',
        'color': Colors.red.shade400,
        'onTap': () => _showLogoutDialog(context, isDark),
        'isDestructive': true,
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark 
              ? Colors.black.withOpacity(0.2) 
              : AppColors.primary.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              _buildAccountTile(
                icon: item['icon'] as IconData,
                title: item['title'] as String,
                color: item['color'] as Color,
                onTap: item['onTap'] as VoidCallback,
                isDark: isDark,
                isDestructive: item['isDestructive'] as bool? ?? false,
              ),
              if (index < items.length - 1) _buildDivider(isDark),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAccountTile({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
    bool isDestructive = false,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: isDestructive 
            ? Colors.red.shade400 
            : (isDark ? Colors.white : AppColors.ink),
          letterSpacing: -0.3,
        ),
      ),
      trailing: Icon(
        isDestructive ? Icons.exit_to_app_rounded : Icons.chevron_right_rounded,
        size: isDestructive ? 22 : 18,
        color: isDestructive 
          ? Colors.red.shade400 
          : (isDark ? Colors.grey.shade500 : Colors.grey.shade400),
      ),
    );
  }

  // ===== DIVIDER =====
  Widget _buildDivider(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
      ),
    );
  }

  // ===== LOGOUT DIALOG =====
  Future<void> _showLogoutDialog(BuildContext context, bool isDark) async {
    final ok = await AppFeedback.confirm(
      context,
      title: 'Se déconnecter ?',
      message: 'Vous devrez saisir à nouveau votre matricule et votre mot de passe.',
      confirmLabel: 'Déconnexion',
      icon: Icons.logout_rounded,
      color: AppColors.danger,
    );
    if (ok) await _authentificationController.logout();
  }

  // ===== CHARTE DIALOG =====
  void _showCharteDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.description_rounded,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Charte 3AV',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : AppColors.ink,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📋 Règlement intérieur',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '• Respect des règles de la communauté\n'
              '• Confidentialité des données\n'
              '• Utilisation responsable\n'
              '• Entraide et solidarité',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                height: 1.8,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Fermer',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
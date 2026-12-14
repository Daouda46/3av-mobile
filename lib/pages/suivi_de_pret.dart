import 'package:catalogue_3av/widgets/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../controllers/finance_controller.dart';
import '../model/suivi_pret.dart';

class SuiviPretsPage extends StatefulWidget {
  const SuiviPretsPage({super.key});

  @override
  State<SuiviPretsPage> createState() => _SuiviPretsPageState();
}

class _SuiviPretsPageState extends State<SuiviPretsPage> with SingleTickerProviderStateMixin {
  final FinanceController controller = Get.put(FinanceController());
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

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
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getListeSuiviPret();
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "En attente";
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String _formatDateTime(DateTime? date) {
    if (date == null) return "En attente";
    return DateFormat('dd/MM/yyyy').format(date);
  }

  final formatMontant = NumberFormat.currency(
    locale: 'fr_FR',
    symbol: 'FCFA',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : AppColors.background,
      appBar: _buildAppBar(isDark),
      body: Obx(() {
        if (controller.isLoading.value) {
          return _buildShimmerLoading();
        }

        if (controller.suiviPrets.isEmpty) {
          return _buildEmptyState(isDark);
        }

        return FadeTransition(
          opacity: _fadeAnimation,
          child: RefreshIndicator(
            onRefresh: () => controller.getListeSuiviPret(),
            color: const Color.fromARGB(255, 13, 138, 92),
            backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: controller.suiviPrets.length,
              itemBuilder: (context, index) {
                final pret = controller.suiviPrets[index];
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 400),
                  child: SlideAnimation(
                    verticalOffset: 50,
                    child: FadeInAnimation(
                      child: _buildPretCard(pret, isDark),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      }),
    );
  }

  // ===== APP BAR =====
  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Suivi des prêts',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          Obx(() {
            final count = controller.suiviPrets.length;
            return Text(
              '$count prêt${count > 1 ? 's' : ''} en cours',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.7),
              ),
            );
          }),
        ],
      ),
      centerTitle: false,
      elevation: 0,
      backgroundColor: AppColors.primaryDark,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: AppBarStyle.toolbarHeight,
      systemOverlayStyle: AppBarStyle.overlay,
      shape: AppBarStyle.shape,
      flexibleSpace: AppBarStyle.background,
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 8),
          child: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.refresh_rounded, size: 22),
            ),
            onPressed: () => controller.getListeSuiviPret(),
            splashRadius: 28,
          ),
        ),
      ],
    );
  }

  // ===== PRET CARD =====
  Widget _buildPretCard(SuiviPret pret, bool isDark) {
    final isRefused = pret.statut == 3;
    final isApproved = pret.statut == 2;
    final isPending = pret.statut == 1;

    final List<String> labels = ['Président', 'Trésorière', 'Paiement'];
    final List<DateTime?> dates = [
      pret.datePresident,
      pret.dateTresorie,
      pret.datePaiement,
    ];

    int firstNullIndex = dates.indexWhere((d) => d == null);
    if (firstNullIndex == -1) firstNullIndex = dates.length;

    // Couleur de statut
    Color statusColor;
    String statusLabel;
    IconData statusIcon;
    
    if (isRefused) {
      statusColor = Colors.red.shade400;
      statusLabel = 'Réfusé';
      statusIcon = Icons.cancel_rounded;
    } else if (isApproved) {
      statusColor = Colors.green.shade400;
      statusLabel = 'Approuvé';
      statusIcon = Icons.check_circle_rounded;
    } else {
      statusColor = Colors.orange.shade400;
      statusLabel = 'En cours';
      statusIcon = Icons.hourglass_top_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark 
              ? Colors.black.withOpacity(0.3) 
              : AppColors.primary.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showPretDetails(pret, isDark),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade100,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header : Montant + Statut
                Row(
                  children: [
                    // Icône montant
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            statusColor.withOpacity(0.2),
                            statusColor.withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.attach_money_rounded,
                        color: statusColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatMontant.format(pret.montant),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.ink,
                              letterSpacing: -0.5,
                            ),
                          ),
                          Text(
                            'Demande de prêt',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Badge statut
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: statusColor.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            statusIcon,
                            size: 16,
                            color: statusColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            statusLabel,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ===== TIMELINE =====
                Container(
                  height: 130,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: List.generate(labels.length, (i) {
                      final date = dates[i];
                      
                      String status;
                      if (isRefused) {
                        status = i == 0 ? "refusé" : "en attente";
                      } else {
                        if (date != null) {
                          status = "validé";
                        } else if (i == firstNullIndex) {
                          status = "en cours";
                        } else {
                          status = "en attente";
                        }
                      }

                      Color color;
                      IconData icon;
                      switch (status) {
                        case "validé":
                          color = Colors.green.shade400;
                          icon = Icons.check_rounded;
                          break;
                        case "en cours":
                          color = Colors.orange.shade400;
                          icon = Icons.play_arrow_rounded;
                          break;
                        case "refusé":
                          color = Colors.red.shade400;
                          icon = Icons.close_rounded;
                          break;
                        default:
                          color = isDark ? Colors.grey.shade600 : Colors.grey.shade400;
                          icon = Icons.hourglass_empty_rounded;
                      }

                      // Connectors
                      Color leftConnectorColor = Colors.transparent;
                      if (i != 0) {
                        final bool prevValidated = dates[i - 1] != null && !isRefused;
                        leftConnectorColor = prevValidated 
                            ? Colors.green.shade400 
                            : isDark ? Colors.grey.shade700 : Colors.grey.shade300;
                      }

                      Color rightConnectorColor = Colors.transparent;
                      if (i != labels.length - 1) {
                        final bool thisValidated = dates[i] != null && !isRefused;
                        rightConnectorColor = thisValidated 
                            ? Colors.green.shade400 
                            : isDark ? Colors.grey.shade700 : Colors.grey.shade300;
                      }

                      return Expanded(
                        child: Column(
                          children: [
                            // Ligne + Cercle
                            Row(
                              children: [
                                if (i != 0)
                                  Expanded(
                                    child: Container(
                                      height: 3,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            leftConnectorColor,
                                            leftConnectorColor.withOpacity(0.3),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: color != Colors.transparent
                                        ? LinearGradient(
                                            colors: [
                                              color,
                                              color.withOpacity(0.7),
                                            ],
                                          )
                                        : null,
                                    color: color == Colors.transparent 
                                        ? isDark ? Colors.grey.shade700 : Colors.grey.shade200
                                        : null,
                                    boxShadow: [
                                      if (status == "en cours")
                                        BoxShadow(
                                          color: color.withOpacity(0.4),
                                          blurRadius: 12,
                                          spreadRadius: 2,
                                        ),
                                    ],
                                  ),
                                  child: Icon(
                                    icon,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                                if (i != labels.length - 1)
                                  Expanded(
                                    child: Container(
                                      height: 3,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            rightConnectorColor.withOpacity(0.3),
                                            rightConnectorColor,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Label
                            Text(
                              labels[i],
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.grey.shade300 : AppColors.ink,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 2),
                            // Date / Status
                            Text(
                              status == "validé"
                                  ? _formatDate(date)
                                  : status == "refusé"
                                  ? _formatDate(date)
                                  : status == "en cours"
                                  ? "En cours..."
                                  : "En attente",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: status == "en cours" 
                                    ? FontWeight.w700 
                                    : FontWeight.w500,
                                color: status == "refusé"
                                    ? Colors.red.shade400
                                    : status == "en cours"
                                    ? Colors.orange.shade400
                                    : isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),

                // ===== BADGES INFOS =====
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (pret.datePresident != null)
                      _buildInfoChip(
                        icon: Icons.calendar_today_rounded,
                        label: DateFormat('dd/MM/yyyy').format(pret.datePresident!),
                        isDark: isDark,
                      ),
                    if (pret.datePresident != null) const SizedBox(width: 8),
                    _buildInfoChip(
                      icon: Icons.person_rounded,
                      label: 'ID: ${pret.id}',
                      isDark: isDark,
                    ),
                    const Spacer(),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===== INFO CHIP =====
  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.fill,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: isDark ? Colors.grey.shade500 : Colors.grey.shade500),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ===== DETAILS BOTTOM SHEET =====
  void _showPretDetails(SuiviPret pret, bool isDark) {
    final isRefused = pret.statut == 3;
    final isApproved = pret.statut == 2;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: DraggableScrollableSheet(
            initialChildSize: 0.6,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            expand: false,
            builder: (context, scrollController) => SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    
                    // Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.receipt_long_rounded,
                            color: AppColors.primary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Détails du prêt',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                'ID: ${pret.id}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isRefused 
                                ? Colors.red.shade50 
                                : isApproved 
                                ? Colors.green.shade50 
                                : Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isRefused 
                                  ? Colors.red.shade200 
                                  : isApproved 
                                  ? Colors.green.shade200 
                                  : Colors.orange.shade200,
                            ),
                          ),
                          child: Text(
                            isRefused ? 'Réfusé' : isApproved ? 'Approuvé' : 'En cours',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isRefused 
                                  ? Colors.red.shade400 
                                  : isApproved 
                                  ? Colors.green.shade400 
                                  : Colors.orange.shade400,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Montant
                    _detailInfoRow(
                      icon: Icons.attach_money_rounded,
                      label: 'Montant',
                      value: formatMontant.format(pret.montant),
                      isDark: isDark,
                    ),
                    const Divider(),
                    
                    // Date demande
                    _detailInfoRow(
                      icon: Icons.calendar_today_rounded,
                      label: 'Date de demande',
                      value: pret.datePresident != null 
                          ? DateFormat('dd/MM/yyyy').format(pret.datePresident!)
                          : 'Non spécifiée',
                      isDark: isDark,
                    ),
                    const Divider(),
                    
                    // Président
                    _detailInfoRow(
                      icon: Icons.person_rounded,
                      label: 'Validation Président',
                      value: pret.datePresident != null 
                          ? DateFormat('dd/MM/yyyy').format(pret.datePresident!)
                          : 'En attente',
                      isDark: isDark,
                      valueColor: pret.datePresident != null 
                          ? Colors.green.shade400 
                          : Colors.grey.shade400,
                    ),
                    const Divider(),
                    
                    // Trésorière
                    _detailInfoRow(
                      icon: Icons.person_rounded,
                      label: 'Validation Trésorière',
                      value: pret.dateTresorie != null 
                          ? DateFormat('dd/MM/yyyy').format(pret.dateTresorie!)
                          : 'En attente',
                      isDark: isDark,
                      valueColor: pret.dateTresorie != null 
                          ? Colors.green.shade400 
                          : Colors.grey.shade400,
                    ),
                    const Divider(),
                    
                    // Paiement
                    _detailInfoRow(
                      icon: Icons.payment_rounded,
                      label: 'Date de paiement',
                      value: pret.datePaiement != null 
                          ? DateFormat('dd/MM/yyyy').format(pret.datePaiement!)
                          : 'En attente',
                      isDark: isDark,
                      valueColor: pret.datePaiement != null 
                          ? Colors.green.shade400 
                          : Colors.grey.shade400,
                    ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? (isDark ? Colors.white : AppColors.ink),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== SHIMMER LOADING =====
  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (context, index) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 100,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 60,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 80,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== EMPTY STATE =====
  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A1A1A) : AppColors.fill,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.credit_card_off_rounded,
                size: 60,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Aucun prêt trouvé',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.grey.shade300 : AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vous n\'avez pas encore de demande de prêt',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => controller.getListeSuiviPret(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                'Actualiser',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
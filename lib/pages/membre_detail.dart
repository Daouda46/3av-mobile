import 'package:catalogue_3av/widgets/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/constants.dart';
import '../controllers/auth_controller.dart';
import '../sreems/contact_user.dart';

class MembreDetail extends StatefulWidget {
  /// Si renseigné, n'affiche que les membres de cette localité.
  final int? localiteId;
  final String? localiteLabel;
  const MembreDetail({super.key, this.localiteId, this.localiteLabel});

  @override
  State<MembreDetail> createState() => _MembreDetailState();
}

class _MembreDetailState extends State<MembreDetail> with TickerProviderStateMixin {
  final AuthentificationController _authentificationController = Get.find<AuthentificationController>();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  
  // Animation controllers pour les cartes
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  
  // Focus node pour la recherche
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    
    // Animation d'entrée
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _fadeController.forward();

    // Charger le personnel
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authentificationController.getListePersonnel();
    });

    // Écouter le scroll pour animations
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // Déclenche un rebuild pour l'animation d'ombre des cartes
    if (_scrollController.position.userScrollDirection != ScrollDirection.idle) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  List getFilteredPersonnel() {
    final searchTerm = _searchController.text.toLowerCase().trim();
    final localiteId = widget.localiteId;
    final personnel = _authentificationController.listePersonnel
        .where((p) => localiteId == null || p.localiteId == localiteId)
        .toList();

    if (searchTerm.isEmpty) return personnel;

    return personnel.where((p) {
      return p.nom.toLowerCase().contains(searchTerm) ||
          p.prenom.toLowerCase().contains(searchTerm) ||
          (p.localite?.toLowerCase().contains(searchTerm) ?? false) ||
          (p.telephone?.contains(searchTerm) ?? false);
    }).toList();
  }

  Future<void> _reloadPersonnel() async {
    await _authentificationController.getListePersonnel();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : AppColors.background,
      appBar: _buildAppBar(isDark),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(isDark),
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Obx(() {
                  final filteredList = getFilteredPersonnel();
                  
                  if (_authentificationController.isLoading.value) {
                    return _buildShimmerGrid();
                  }
                  
                  if (filteredList.isEmpty) {
                    return _buildEmptyState(isDark);
                  }
                  
                  return RefreshIndicator(
                    onRefresh: _reloadPersonnel,
                    color: AppColors.primary,
                    backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
                    // Grille de 2 colonnes dont la hauteur suit le contenu :
                    // les noms longs passent à la ligne au lieu d'être coupés.
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      itemCount: (filteredList.length + 1) ~/ 2,
                      itemBuilder: (context, row) {
                        final i = row * 2;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: _buildUserCard(filteredList[i], i, isDark)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: i + 1 < filteredList.length
                                      ? _buildUserCard(filteredList[i + 1], i + 1, isDark)
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============= APP BAR =============
  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      backgroundColor: AppColors.primaryDark,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: AppBarStyle.toolbarHeight,
      systemOverlayStyle: AppBarStyle.overlay,
      shape: AppBarStyle.shape,
      flexibleSpace: AppBarStyle.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
        splashRadius: 24,
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.localiteLabel != null ? widget.localiteLabel! : 'Tous les membres',
            style: AppTheme.font(size: 18, weight: FontWeight.w800, color: Colors.white),
          ),
          Obx(() {
            final count = getFilteredPersonnel().length;
            return Text(
              '$count membre${count > 1 ? 's' : ''}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: Colors.white.withOpacity(0.8),
              ),
            );
          }),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          onPressed: _reloadPersonnel,
          splashRadius: 24,
        ),
      ],
    );
  }

  // ============= SEARCH BAR =============
  Widget _buildSearchBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F0F0F) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : AppColors.fill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? const Color(0xFF2A2A2A) : Colors.transparent,
            width: 1,
          ),
        ),
        child: TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            color: isDark ? Colors.white : AppColors.ink,
          ),
          decoration: InputDecoration(
            hintText: 'Rechercher un membre, une localité...',
            hintStyle: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: isDark ? Colors.grey.shade500 : AppColors.primary,
              size: 22,
            ),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                      size: 20,
                    ),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ),
    );
  }

  // ============= USER CARD =============
  Widget _buildUserCard(user, int index, bool isDark) {
    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 400 + (index * 50)),
      tween: Tween<double>(begin: 0, end: 1),
      curve: Curves.easeOutCubic,
      builder: (context, double value, child) {
        return Transform.scale(
          scale: 0.9 + (value * 0.1),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ContactUser(user: user),
          ),
        ),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark 
                ? [const Color(0xFF1A1A1A), const Color(0xFF222222)]
                : [Colors.white, AppColors.background],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark 
                ? const Color(0xFF2A2A2A) 
                : Colors.grey.shade200,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark 
                  ? Colors.black.withOpacity(0.3) 
                  : AppColors.primary.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
                spreadRadius: 2,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Avatar avec badge de statut
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primary.withOpacity(0.2),
                            AppColors.primary.withOpacity(0.05),
                          ],
                        ),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.2),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.15),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: user.image != null && user.image.isNotEmpty
                          ? Image.network(
                              '$imageUrl/${user.image}',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => 
                                Image.asset('images/avatar1.jpg', fit: BoxFit.cover),
                            )
                          : Image.asset('images/avatar1.jpg', fit: BoxFit.cover),
                      ),
                    ),
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: Colors.green.shade400,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Nom
                Text(
                  "${user.nom} ${user.prenom}",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.ink,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                
                // Titre / Fonction (si disponible)
                if (user.fonction != null && user.fonction!.isNotEmpty)
                  Text(
                    user.fonction!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                if ((user.localite ?? '').trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined, size: 12, color: Color(0xFFDC2626)),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            user.localite!,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                const Spacer(),
                
                // Séparateur
                Container(
                  height: 1,
                  width: 40,
                  color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
                ),
                const SizedBox(height: 8),
                
                // Téléphone
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.phone_rounded,
                      size: 14,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        user.telephone ?? 'Non défini',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                      ),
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

  // ============= EMPTY STATE =============
  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A1A) : AppColors.fill,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.people_outline_rounded,
              size: 48,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Aucun membre trouvé',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade300 : AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Aucun membre n\'est rattaché à ce service',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  // ============= SHIMMER LOADING =============
  Widget _buildShimmerGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 80,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 60,
              height: 10,
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
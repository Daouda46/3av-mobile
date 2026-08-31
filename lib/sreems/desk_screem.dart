import 'package:catalogue_3av/main.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:graphview/GraphView.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/constants.dart';
import '../widgets/navbar_roots.dart';

class OrgChartPage extends StatelessWidget {
  const OrgChartPage({super.key});

  // Données des membres
  static const Map<String, Map<String, String>> nodeData = {
    'PRESIDENT': {
      'name': 'BERTE A Sidick',
      'position': 'PRÉSIDENT',
      'email': 'Aboubacar@gmail.com',
      'phone': '0101365610 / 0707601291',
      'image': 'doctor5.jpeg',
      'color': '#6C63FF',
    },
    'VICE': {
      'name': 'KOUA Guillaume',
      'position': 'VICE-PRÉSIDENT',
      'email': 'bob@example.com',
      'phone': '0141048494 / 0708746383',
      'image': 'doctor5.jpeg',
      'color': '#4F46E5',
    },
    'CONSEILLER': {
      'name': 'MEL Meless Darius',
      'position': 'CONSEILLER SOCIAL',
      'email': 'meless@gmail.com',
      'phone': '0708115631 / 0103403536',
      'image': 'doctor5.jpeg',
      'color': '#7C3AED',
    },
    'SECRETAIRE': {
      'name': 'KOUAME K Fulgence',
      'position': 'SECRÉTAIRE GÉNÉRAL',
      'email': 'konan@gmail.com',
      'phone': '0141525487',
      'image': 'doctor5.jpeg',
      'color': '#0891B2',
    },
    'TRESORIERE': {
      'name': 'KOUAKOU E A Juska',
      'position': 'TRÉSORIÈRE GÉNÉRALE',
      'email': 'juska@gmail.com',
      'phone': '0757331486',
      'image': 'Juska.jpg',
      'color': '#059669',
    },
    'SECRETAIRE-ADJOINT': {
      'name': 'KOUASSI S V Elysée',
      'position': 'SECRÉTAIRE GÉNÉRAL ADJOINT',
      'email': 'vincent@gmail.com',
      'phone': '0546134587',
      'image': 'doctor5.jpeg',
      'color': '#0D9488',
    },
    'TRESORIERE-ADJOINTE': {
      'name': 'GNEPA epse KOUAME',
      'position': 'TRÉSORIÈRE GÉNÉRALE ADJOINTE',
      'email': 'juska@gmail.com',
      'phone': '0506010204',
      'image': 'doctor5.jpeg',
      'color': '#D97706',
    },
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final Graph graph = Graph()..isTree = true;
    final BuchheimWalkerConfiguration builder = BuchheimWalkerConfiguration()
      ..siblingSeparation = 1
      ..levelSeparation = 50
      ..subtreeSeparation = 4
      ..orientation = BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM;

    // Création des nœuds
    final ceo = Node.Id('PRESIDENT');
    final cto = Node.Id('VICE');
    final cfo = Node.Id('CONSEILLER');
    final dev1 = Node.Id('SECRETAIRE');
    final adjoint = Node.Id('SECRETAIRE-ADJOINT');
    final dev2 = Node.Id('TRESORIERE');
    final adjointe = Node.Id('TRESORIERE-ADJOINTE');

    graph.addEdge(ceo, cto);
    graph.addEdge(ceo, cfo);
    graph.addEdge(cto, dev1);
    graph.addEdge(cto, dev2);
    graph.addEdge(dev1, adjoint);
    graph.addEdge(dev2, adjointe);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF8FAFC),
      appBar: _buildAppBar(isDark),
      body: InteractiveViewer(
        constrained: false,
        boundaryMargin: const EdgeInsets.all(40),
        minScale: 0.1,
        maxScale: 3.0,
        child: GraphView(
          graph: graph,
          algorithm: BuchheimWalkerAlgorithm(
            builder,
            TreeEdgeRenderer(builder),
          ),
          builder: (Node node) {
            final nodeId = node.key!.value as String;
            return _buildCustomNode(nodeId, isDark, context); // 🔥 Passer context ici
          },
        ),
      ),
    );
  }

  // ===== APP BAR =====
  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Organigramme',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          Text(
            'Bureau des 3AV',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
      centerTitle: false,
      elevation: 0,
      backgroundColor: const Color(0xFF6C63FF),
      foregroundColor: Colors.white,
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
              child: const Icon(Icons.zoom_in_rounded, size: 22),
            ),
            onPressed: () {
              // Action zoom in
            },
            splashRadius: 28,
          ),
        ),
      ],
    );
  }

  // ===== NŒUD PERSONNALISÉ =====
  Widget _buildCustomNode(String id, bool isDark, BuildContext context) { // 🔥 Ajouter context
    final data = nodeData[id];
    if (data == null) return const SizedBox.shrink();

    final colorHex = data['color'] ?? '#6C63FF';
    final Color nodeColor = _getColor(colorHex);
    final bool isRoot = id == 'PRESIDENT';

    return GestureDetector(
      onTap: () => _showMemberDetails(context, data, nodeColor, isDark), // 🔥 Passer context
      child: Container(
        width: isRoot ? 200 : 170,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              nodeColor,
              _darkenColor(nodeColor, 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(isRoot ? 0.4 : 0.2),
            width: isRoot ? 2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: nodeColor.withOpacity(0.3),
              blurRadius: isRoot ? 20 : 12,
              offset: const Offset(0, 4),
              spreadRadius: isRoot ? 2 : 0,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.4),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: isRoot ? 32 : 26,
                backgroundImage: AssetImage("images/${data['image']!}"),
                onBackgroundImageError: (_, __) {},
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.1),
                        Colors.white.withOpacity(0.05),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Nom
            Text(
              data['name']!,
              style: GoogleFonts.inter(
                fontSize: isRoot ? 14 : 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.3,
              ),
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            // Poste
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                data['position']!,
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.9),
                ),
                maxLines: 2,
                textAlign: TextAlign.center,
              ),
            ),
            if (isRoot) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.yellow.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.yellow.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 10,
                      color: Colors.yellow.shade400,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Président',
                      style: GoogleFonts.inter(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: Colors.yellow.shade200,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ===== DIALOGUE DES DÉTAILS =====
  void _showMemberDetails(BuildContext context, Map<String, String> data, Color color, bool isDark) {
    showDialog(
      context: context,
      builder: (BuildContext context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        elevation: 0,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // En-tête avec dégradé
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color,
                        _darkenColor(color, 0.15),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 45,
                          backgroundImage: AssetImage("images/${data['image']!}"),
                          onBackgroundImageError: (_, __) {},
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        data['name']!,
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          data['position']!,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                
                // Informations de contact
                _detailInfoRow(
                  icon: Icons.email_rounded,
                  label: 'Email',
                  value: data['email']!,
                  isDark: isDark,
                  onTap: () => _launchEmail(data['email']!),
                ),
                const SizedBox(height: 12),
                _detailInfoRow(
                  icon: Icons.phone_rounded,
                  label: 'Téléphone',
                  value: data['phone']!,
                  isDark: isDark,
                  onTap: () => _launchPhone(data['phone']!),
                ),
                
                const SizedBox(height: 20),
                
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                        label: Text(
                          'Fermer',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          side: BorderSide(
                            color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _launchPhone(data['phone']!);
                        },
                        icon: const Icon(Icons.phone_rounded),
                        label: Text(
                          'Appeler',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C63FF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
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

  // ===== DETAIL INFO ROW =====
  Widget _detailInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 18,
                color: const Color(0xFF6C63FF),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    value,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
              ),
          ],
        ),
      ),
    );
  }

  // ===== LAUNCHERS =====
  void _launchPhone(String phone) async {
    try {
      // Nettoyer le numéro
      final cleanPhone = phone.replaceAll(' ', '').replaceAll('/', '').split('-').first;
      final url = 'tel:$cleanPhone';
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      }
    } catch (_) {
      // Gérer l'erreur
    }
  }

  void _launchEmail(String email) async {
    try {
      final url = 'mailto:$email';
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      }
    } catch (_) {
      // Gérer l'erreur
    }
  }

  // ===== UTILS COULEURS =====
  Color _getColor(String hex) {
    try {
      if (hex.isEmpty) return const Color(0xFF6C63FF);
      return Color(int.parse(hex.replaceFirst('#', '0xff')));
    } catch (_) {
      return const Color(0xFF6C63FF);
    }
  }

  Color _darkenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    final darkened = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return darkened.toColor();
  }
}
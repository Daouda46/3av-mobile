import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:graphview/GraphView.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/ui/ui.dart';

class OrgChartPage extends StatefulWidget {
  const OrgChartPage({super.key});

  /// Membres du bureau. `image` vide = initiales affichées.
  static const Map<String, Map<String, String>> nodeData = {
    'PRESIDENT': {
      'name': 'BERTE A Sidick',
      'position': 'Président',
      'email': 'Aboubacar@gmail.com',
      'phone': '0101365610 / 0707601291',
      'image': '',
      'color': '#1565D8',
    },
    'VICE': {
      'name': 'KOUA Guillaume',
      'position': 'Vice-Président',
      'email': 'bob@example.com',
      'phone': '0141048494 / 0708746383',
      'image': '',
      'color': '#0B3B8C',
    },
    'CONSEILLER': {
      'name': 'MEL Meless Darius',
      'position': 'Conseiller social',
      'email': 'meless@gmail.com',
      'phone': '0708115631 / 0103403536',
      'image': '',
      'color': '#7C3AED',
    },
    'SECRETAIRE': {
      'name': 'KOUAME K Fulgence',
      'position': 'Secrétaire général',
      'email': 'konan@gmail.com',
      'phone': '0141525487',
      'image': '',
      'color': '#0891B2',
    },
    'SECRETAIRE-ADJOINT': {
      'name': 'KOUASSI S V Elysée',
      'position': 'Secrétaire général adjoint',
      'email': 'vincent@gmail.com',
      'phone': '0546134587',
      'image': '',
      'color': '#0D9488',
    },
    'TRESORIERE': {
      'name': 'KOUAKOU E A Juska',
      'position': 'Trésorière générale',
      'email': 'juska@gmail.com',
      'phone': '0757331486',
      'image': 'images/Juska.jpg',
      'color': '#1F9D55',
    },
    'TRESORIERE-ADJOINTE': {
      'name': 'GNEPA epse KOUAME',
      'position': 'Trésorière générale adjointe',
      'email': 'juska@gmail.com',
      'phone': '0506010204',
      'image': '',
      'color': '#FF8A1F',
    },
  };

  @override
  State<OrgChartPage> createState() => _OrgChartPageState();
}

class _OrgChartPageState extends State<OrgChartPage> {
  bool _chartView = false;

  static const _groups = [
    (title: 'Direction', icon: Icons.workspace_premium_rounded, ids: ['VICE', 'CONSEILLER']),
    (title: 'Secrétariat', icon: Icons.edit_note_rounded, ids: ['SECRETAIRE', 'SECRETAIRE-ADJOINT']),
    (title: 'Trésorerie', icon: Icons.savings_rounded, ids: ['TRESORIERE', 'TRESORIERE-ADJOINTE']),
  ];

  Map<String, String> _d(String id) => OrgChartPage.nodeData[id]!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          GradientHeader(
            eyebrow: 'Amicale 3AV',
            title: 'Le Bureau',
            subtitle: '${OrgChartPage.nodeData.length} membres élus à votre écoute',
            bottom: _buildToggle(),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _chartView ? _buildChart() : _buildTeam(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggle() {
    Widget seg(String label, IconData icon, bool value) {
      final selected = _chartView == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _chartView = value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: selected ? AppColors.primary : Colors.white),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: AppTheme.font(
                    size: 14,
                    weight: FontWeight.w700,
                    color: selected ? AppColors.primary : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          seg('Équipe', Icons.view_agenda_rounded, false),
          seg('Organigramme', Icons.account_tree_rounded, true),
        ],
      ),
    );
  }

  // ── Vue équipe ─────────────────────────────────────────────
  Widget _buildTeam() {
    final president = _d('PRESIDENT');
    final children = <Widget>[
      _PresidentCard(data: president, onTap: () => _showMemberDetails(president)),
      for (final g in _groups) ...[
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 12),
          child: Row(
            children: [
              IconBadge(icon: g.icon, size: 30, radius: 9),
              const SizedBox(width: 10),
              Text(g.title, style: AppTheme.font(size: 16, weight: FontWeight.w800)),
            ],
          ),
        ),
        for (final id in g.ids)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _MemberTile(data: _d(id), onTap: () => _showMemberDetails(_d(id))),
          ),
      ],
    ];

    return AnimationLimiter(
      key: const ValueKey('team'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        physics: const BouncingScrollPhysics(),
        children: AnimationConfiguration.toStaggeredList(
          duration: const Duration(milliseconds: 400),
          childAnimationBuilder: (w) => SlideAnimation(verticalOffset: 30, child: FadeInAnimation(child: w)),
          children: children,
        ),
      ),
    );
  }

  // ── Vue organigramme ───────────────────────────────────────
  Widget _buildChart() {
    final graph = Graph()..isTree = true;
    final builder = BuchheimWalkerConfiguration()
      ..siblingSeparation = 20
      ..levelSeparation = 50
      ..subtreeSeparation = 30
      ..orientation = BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM;

    final ceo = Node.Id('PRESIDENT');
    final vice = Node.Id('VICE');
    final sec = Node.Id('SECRETAIRE');
    final tres = Node.Id('TRESORIERE');
    graph.addEdge(ceo, vice);
    graph.addEdge(ceo, Node.Id('CONSEILLER'));
    graph.addEdge(vice, sec);
    graph.addEdge(vice, tres);
    graph.addEdge(sec, Node.Id('SECRETAIRE-ADJOINT'));
    graph.addEdge(tres, Node.Id('TRESORIERE-ADJOINTE'));

    return Stack(
      key: const ValueKey('chart'),
      children: [
        InteractiveViewer(
          constrained: false,
          boundaryMargin: const EdgeInsets.all(120),
          minScale: 0.3,
          maxScale: 2.5,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 60),
            child: GraphView(
              graph: graph,
              algorithm: BuchheimWalkerAlgorithm(builder, TreeEdgeRenderer(builder)),
              paint: Paint()
                ..color = AppColors.primaryLight.withOpacity(0.5)
                ..strokeWidth = 2
                ..style = PaintingStyle.stroke,
              builder: (Node node) {
                final id = node.key!.value as String;
                return _ChartNode(data: _d(id), root: id == 'PRESIDENT', onTap: () => _showMemberDetails(_d(id)));
              },
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 16,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.ink.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.pinch_rounded, size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                  Text('Pincez pour zoomer', style: AppTheme.font(size: 12, color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Fiche membre ───────────────────────────────────────────
  void _showMemberDetails(Map<String, String> data) {
    final color = AppColors.fromHex(data['color']);
    final phones = data['phone']!.split('/').map((p) => p.trim()).where((p) => p.isNotEmpty).toList();

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [color, AppColors.darken(color, 0.2)]),
                ),
                child: AppAvatar(name: data['name']!, image: data['image'], size: 92, ringWidth: 3),
              ),
              const SizedBox(height: 14),
              Text(data['name']!, textAlign: TextAlign.center, style: AppTheme.font(size: 20, weight: FontWeight.w800)),
              const SizedBox(height: 6),
              StatusChip(label: data['position']!, color: color, icon: Icons.verified_rounded),
              const SizedBox(height: 20),
              AppCard(
                shadow: false,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(
                  children: [
                    InfoTile(
                      icon: Icons.mail_outline_rounded,
                      label: 'Email',
                      value: data['email']!,
                      color: color,
                      onTap: () => _launchEmail(data['email']!),
                    ),
                    for (final p in phones) ...[
                      const Divider(),
                      InfoTile(
                        icon: Icons.phone_outlined,
                        label: 'Téléphone',
                        value: p,
                        color: color,
                        onTap: () => _launchPhone(p),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _launchEmail(data['email']!),
                      icon: const Icon(Icons.mail_outline_rounded, size: 20),
                      label: const Text('Écrire'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: color),
                      onPressed: () => _launchPhone(phones.first),
                      icon: const Icon(Icons.call_rounded, size: 20),
                      label: const Text('Appeler'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Lanceurs ─────────────────────────────────────────────────
Future<void> _launchPhone(String phone) async {
  final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  final uri = Uri.parse('tel:$clean');
  if (await canLaunchUrl(uri)) await launchUrl(uri);
}

Future<void> _launchEmail(String email) async {
  final uri = Uri.parse('mailto:$email');
  if (await canLaunchUrl(uri)) await launchUrl(uri);
}

// ── Widgets ──────────────────────────────────────────────────
class _PresidentCard extends StatelessWidget {
  final Map<String, String> data;
  final VoidCallback onTap;
  const _PresidentCard({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withOpacity(0.35), blurRadius: 24, offset: const Offset(0, 12)),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: -10,
              top: -10,
              child: Icon(Icons.workspace_premium_rounded, size: 90, color: Colors.white.withOpacity(0.08)),
            ),
            Row(
              children: [
                AppAvatar(
                  name: data['name']!,
                  image: data['image'],
                  size: 72,
                  ringWidth: 3,
                  ringColor: Colors.white.withOpacity(0.6),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StatusChip(label: 'PRÉSIDENT', icon: Icons.star_rounded, onDark: true),
                      const SizedBox(height: 8),
                      Text(
                        data['name']!,
                        style: AppTheme.font(size: 19, weight: FontWeight.w800, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _roundAction(Icons.call_rounded, () => _launchPhone(data['phone']!.split('/').first)),
                          const SizedBox(width: 8),
                          _roundAction(Icons.mail_rounded, () => _launchEmail(data['email']!)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundAction(IconData icon, VoidCallback onTap) => Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
        ),
      );
}

class _MemberTile extends StatelessWidget {
  final Map<String, String> data;
  final VoidCallback onTap;
  const _MemberTile({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.fromHex(data['color']);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          AppAvatar(name: data['name']!, image: data['image'], size: 52),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['name']!, style: AppTheme.font(size: 15, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(data['position']!, style: AppTheme.font(size: 12, weight: FontWeight.w600, color: color)),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: () => _launchPhone(data['phone']!.split('/').first),
            style: IconButton.styleFrom(backgroundColor: color.withOpacity(0.12), foregroundColor: color),
            icon: const Icon(Icons.call_rounded, size: 20),
            tooltip: 'Appeler',
          ),
        ],
      ),
    );
  }
}

class _ChartNode extends StatelessWidget {
  final Map<String, String> data;
  final bool root;
  final VoidCallback onTap;
  const _ChartNode({required this.data, required this.root, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.fromHex(data['color']);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: root ? 190 : 160,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.35), width: root ? 2 : 1.2),
          boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppAvatar(name: data['name']!, image: data['image'], size: root ? 60 : 48),
            const SizedBox(height: 8),
            Text(
              data['name']!,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.font(size: root ? 14 : 12, weight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
              child: Text(
                data['position']!,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: AppTheme.font(size: 10, weight: FontWeight.w700, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

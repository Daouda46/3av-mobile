import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../constants/constants.dart';
import '../controllers/auth_controller.dart';
import '../widgets/ui/ui.dart';

class _PresenceUser {
  final int id;
  final String name;
  final String? image;
  final String? service;
  final bool online;
  final DateTime? lastLogin;
  final DateTime? disconnectedAt;

  _PresenceUser.fromJson(Map<String, dynamic> j)
      : id = j['id'] is int ? j['id'] : int.tryParse('${j['id']}') ?? 0,
        name = '${j['nom'] ?? ''} ${j['prenom'] ?? ''}'.trim(),
        image = j['image']?.toString(),
        service = j['service']?.toString(),
        online = j['online'] == true || j['online'] == 1,
        lastLogin = DateTime.tryParse('${j['last_login_at']}')?.toLocal(),
        disconnectedAt = DateTime.tryParse('${j['disconnected_at']}')?.toLocal();
}

/// Liste des utilisateurs : en ligne (avec heure de connexion) puis
/// hors ligne (avec heure de déconnexion). Actualisée toutes les 30 s.
class ConnectedUsersPage extends StatefulWidget {
  const ConnectedUsersPage({super.key});

  @override
  State<ConnectedUsersPage> createState() => _ConnectedUsersPageState();
}

class _ConnectedUsersPageState extends State<ConnectedUsersPage> {
  final AuthentificationController _auth = Get.find();
  List<_PresenceUser> _users = [];
  bool _loading = true;
  String? _error;
  String _query = '';
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    _load();
    _refresh = Timer.periodic(const Duration(seconds: 30), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    try {
      final response = await http.get(
        Uri.parse('$url/presence/users'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${_auth.token}',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final list = (data['users'] as List? ?? const [])
            .map((e) => _PresenceUser.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (!mounted) return;
        setState(() {
          _users = list;
          _error = null;
          _loading = false;
        });
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        // On garde l'ancienne liste si on en a une.
        if (_users.isEmpty) _error = 'Impossible de charger la liste des utilisateurs.';
      });
    }
  }

  // ── Formatage des heures ───────────────────────────────────
  static String _when(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final time = DateFormat('HH:mm').format(d);
    if (day == today) return 'aujourd\'hui à $time';
    if (day == today.subtract(const Duration(days: 1))) return 'hier à $time';
    return 'le ${DateFormat('dd/MM/yyyy').format(d)} à $time';
  }

  static String _ago(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'à l\'instant';
    if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'il y a ${diff.inHours} h';
    return 'il y a ${diff.inDays} j';
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase().trim();
    final filtered = _users.where((u) {
      if (q.isEmpty) return true;
      return u.name.toLowerCase().contains(q) ||
          (u.service?.toLowerCase().contains(q) ?? false);
    }).toList();
    final online = filtered.where((u) => u.online).toList();
    final offline = filtered.where((u) => !u.online).toList();
    final onlineTotal = _users.where((u) => u.online).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Utilisateurs connectés'),
        titleTextStyle: AppTheme.font(size: 18, weight: FontWeight.w800, color: Colors.white),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: AppBarStyle.toolbarHeight,
        systemOverlayStyle: AppBarStyle.overlay,
        shape: AppBarStyle.shape,
        flexibleSpace: AppBarStyle.background,
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading && _users.isEmpty
            ? const SkeletonList(count: 6)
            : _error != null
                ? ListView(
                    children: [
                      const SizedBox(height: 80),
                      EmptyState(
                        icon: Icons.wifi_off_rounded,
                        title: 'Erreur de chargement',
                        message: _error,
                        actionLabel: 'Réessayer',
                        onAction: _load,
                      ),
                    ],
                  )
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    children: [
                      _summary(onlineTotal, _users.length),
                      const SizedBox(height: 14),
                      TextField(
                        onChanged: (v) => setState(() => _query = v),
                        decoration: const InputDecoration(
                          hintText: 'Rechercher un nom, un service…',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _header('En ligne', online.length, AppColors.success),
                      if (online.isEmpty)
                        _emptyLine('Personne n\'est en ligne pour le moment.')
                      else
                        ...online.map(_tile),
                      const SizedBox(height: 20),
                      _header('Hors ligne', offline.length, AppColors.muted),
                      if (offline.isEmpty)
                        _emptyLine('Aucun utilisateur hors ligne.')
                      else
                        ...offline.map(_tile),
                    ],
                  ),
      ),
    );
  }

  Widget _summary(int online, int total) {
    return AppCard(
      child: Row(
        children: [
          const IconBadge(icon: Icons.wifi_tethering_rounded, color: AppColors.success),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$online en ligne',
                  style: AppTheme.font(size: 20, weight: FontWeight.w800),
                ),
                Text(
                  'sur $total utilisateur${total > 1 ? 's' : ''} de l\'application',
                  style: AppTheme.font(size: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Text(
            'Actualisé\nauto. 30 s',
            textAlign: TextAlign.right,
            style: AppTheme.font(size: 10, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _header(String title, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            '$title ($count)',
            style: AppTheme.font(size: 14, weight: FontWeight.w800, color: AppColors.ink),
          ),
        ],
      ),
    );
  }

  Widget _emptyLine(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(text, style: AppTheme.font(size: 13, color: AppColors.muted)),
      );

  Widget _tile(_PresenceUser u) {
    final isMe = u.id == _auth.user.value?.id;
    final String status;
    if (u.online) {
      status = u.lastLogin != null ? 'Connecté ${_when(u.lastLogin!)}' : 'En ligne';
    } else if (u.disconnectedAt != null) {
      status = 'Déconnecté ${_when(u.disconnectedAt!)} · ${_ago(u.disconnectedAt!)}';
    } else {
      status = 'Hors ligne';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            AppAvatar(name: u.name, image: u.image, size: 48, online: u.online),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMe ? '${u.name} (vous)' : u.name,
                    style: AppTheme.font(size: 14, weight: FontWeight.w700),
                  ),
                  if ((u.service ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        u.service!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.font(size: 12, color: AppColors.body),
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        u.online ? Icons.circle : Icons.schedule_rounded,
                        size: u.online ? 9 : 13,
                        color: u.online ? AppColors.success : AppColors.muted,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          status,
                          style: AppTheme.font(
                            size: 11.5,
                            weight: FontWeight.w600,
                            color: u.online ? AppColors.success : AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

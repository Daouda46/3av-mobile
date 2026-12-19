import 'package:flutter/material.dart';

import '../../model/service_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'app_card.dart';
import 'empty_state.dart';

/// Champ de sélection : affiche la valeur choisie et ouvre une liste
/// avec recherche au toucher (voir [OptionPickerSheet], [ServicePickerSheet]).
class PickerField extends StatelessWidget {
  final String label;
  final IconData icon;
  final String? value;
  final String? subtitle;
  final bool loading;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color fillColor;

  const PickerField({
    super.key,
    required this.label,
    required this.icon,
    this.value,
    this.subtitle,
    this.loading = false,
    this.onTap,
    this.iconColor,
    this.fillColor = AppColors.fill,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = (value ?? '').isNotEmpty;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: loading ? null : onTap,
      child: InputDecorator(
        isEmpty: !hasValue,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 22, color: iconColor),
          suffixIcon: loading
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : const Icon(Icons.keyboard_arrow_down_rounded),
          labelText: label,
          hintText: loading ? 'Chargement…' : 'Choisir',
          fillColor: fillColor,
        ),
        child: !hasValue
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(value!, style: AppTheme.font(size: 14, weight: FontWeight.w600)),
                  if ((subtitle ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(subtitle!, style: AppTheme.font(size: 12, color: AppColors.muted)),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Ouvre une liste simple (id, libellé) avec recherche ; renvoie l'id choisi.
Future<int?> showOptionPicker(
  BuildContext context, {
  required String title,
  required IconData icon,
  required List<({int id, String label})> options,
  int? selectedId,
}) {
  FocusScope.of(context).unfocus();
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => OptionPickerSheet(
      title: title,
      icon: icon,
      options: options,
      selectedId: selectedId,
    ),
  );
}

/// Ouvre la liste des services avec recherche ; renvoie l'id choisi.
Future<int?> showServicePicker(
  BuildContext context, {
  required List<Service> services,
  int? selectedId,
}) {
  FocusScope.of(context).unfocus();
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ServicePickerSheet(services: services, selectedId: selectedId),
  );
}

/// Liste des services avec recherche (nom du service ou structure).
class ServicePickerSheet extends StatefulWidget {
  final List<Service> services;
  final int? selectedId;
  const ServicePickerSheet({super.key, required this.services, this.selectedId});

  @override
  State<ServicePickerSheet> createState() => _ServicePickerSheetState();
}

class _ServicePickerSheetState extends State<ServicePickerSheet> {
  String _query = '';

  static const _zones = ['Central', 'Local', 'Sous-Direction', 'Diaspora'];

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase().trim();
    final items = widget.services.where((s) {
      if (q.isEmpty) return true;
      return s.libelle.toLowerCase().contains(q) ||
          (s.structureController?.toLowerCase().contains(q) ?? false);
    }).toList()
      ..sort((a, b) => a.libelle.toLowerCase().compareTo(b.libelle.toLowerCase()));

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.85,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Choisir mon service',
                    style: AppTheme.font(size: 18, weight: FontWeight.w800),
                  ),
                ),
                Text(
                  '${items.length}',
                  style: AppTheme.font(size: 13, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Rechercher un service, une structure…',
                prefixIcon: Icon(Icons.search_rounded),
                fillColor: AppColors.fill,
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Aucun service trouvé',
                    message: 'Essayez un autre mot-clé.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _tile(items[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tile(Service s) {
    final selected = s.id == widget.selectedId;
    final zone = s.localite >= 0 && s.localite < _zones.length ? _zones[s.localite] : null;
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.fill,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.pop(context, s.id),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(
                icon: Icons.apartment_rounded,
                color: AppColors.fromHex(s.couleur),
                size: 36,
                radius: 11,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.libelle, style: AppTheme.font(size: 14, weight: FontWeight.w700)),
                    if ((s.structureController ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        s.structureController!,
                        style: AppTheme.font(size: 12, color: AppColors.body),
                      ),
                    ],
                    if (zone != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        zone,
                        style: AppTheme.font(size: 11, weight: FontWeight.w600, color: AppColors.muted),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.check_circle_rounded, color: AppColors.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Liste simple (id, libellé) avec recherche, au même style que la liste
/// des services. Renvoie l'id choisi.
class OptionPickerSheet extends StatefulWidget {
  final String title;
  final IconData icon;
  final List<({int id, String label})> options;
  final int? selectedId;
  const OptionPickerSheet({
    super.key,
    required this.title,
    required this.icon,
    required this.options,
    this.selectedId,
  });

  @override
  State<OptionPickerSheet> createState() => _OptionPickerSheetState();
}

class _OptionPickerSheetState extends State<OptionPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase().trim();
    final items = widget.options.where((o) => q.isEmpty || o.label.toLowerCase().contains(q)).toList()
      ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    final title = widget.title.toLowerCase();

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.85,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Choisir ${const ['fonction', 'localité'].contains(title) ? 'ma' : 'mon'} $title',
                    style: AppTheme.font(size: 18, weight: FontWeight.w800),
                  ),
                ),
                Text('${items.length}', style: AppTheme.font(size: 13, color: AppColors.muted)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Rechercher…',
                prefixIcon: const Icon(Icons.search_rounded),
                fillColor: AppColors.fill,
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Aucun résultat',
                    message: 'Essayez un autre mot-clé.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _tile(items[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tile(({int id, String label}) o) {
    final selected = o.id == widget.selectedId;
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.fill,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.pop(context, o.id),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              IconBadge(icon: widget.icon, color: AppColors.primary, size: 36, radius: 11),
              const SizedBox(width: 12),
              Expanded(
                child: Text(o.label, style: AppTheme.font(size: 14, weight: FontWeight.w700)),
              ),
              if (selected)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.check_circle_rounded, color: AppColors.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:catalogue_3av/widgets/ui/ui.dart';
import 'dart:io';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../constants/constants.dart';
import '../controllers/auth_controller.dart';
import '../controllers/finance_controller.dart';
import '../model/emploi.dart';
import '../model/fonction.dart';
import '../model/grade.dart';
import '../model/Localite.dart';
import '../model/service_model.dart';

class EditProfileScreen extends StatefulWidget {
  static String routeName = 'EditProfileScreen';

  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthentificationController _authController = Get.find();
  final FinanceController _financeController = Get.put(FinanceController());

  late TextEditingController nomController;
  late TextEditingController prenomController;
  late TextEditingController matriculeController;
  late TextEditingController emailController;
  late TextEditingController telephoneController;

  int? selectedFonctionId;
  int? selectedEmploiId;
  int? selectedRoleId;
  int? selectedGradeId;
  int? selectedServiceId;
  int? selectedLocaliteId;

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  final List<Map<String, dynamic>> fonctions = [
    {'id': 1, 'label': 'Manager'},
    {'id': 2, 'label': 'Développeur'},
    {'id': 3, 'label': 'Designer'},
    {'id': 4, 'label': 'Comptable'},
  ];

  final List<Map<String, dynamic>> emplois = [
    {'id': 1, 'label': 'CDI'},
    {'id': 2, 'label': 'CDD'},
    {'id': 3, 'label': 'Freelance'},
    {'id': 4, 'label': 'Stagiaire'},
  ];

  final List<Map<String, dynamic>> roles = [
    {'id': 1, 'label': 'Administrateur'},
    {'id': 2, 'label': 'Utilisateur'},
    {'id': 3, 'label': 'Modérateur'},
  ];

  final List<Map<String, dynamic>> grades = [
    {'id': 1, 'label': 'Junior'},
    {'id': 2, 'label': 'Intermédiaire'},
    {'id': 3, 'label': 'Senior'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _financeController.getListeEmplois();
      _financeController.getListeFonctions();
      _financeController.getListeGrades();
      if (_financeController.localites.isEmpty) {
        _financeController.getListeLocalite();
      }
      if (_authController.listeService.isEmpty) {
        _authController.getListeService();
      }
    });
    // _financeController.getListeEmplois().then((_) {
    //   setState(() {}); // force rebuild quand la liste est dispo
    // });
    // _financeController.getListeFonctions().then((_) {
    //   setState(() {});
    // });
    // _financeController.getListeGrades().then((_) {
    //   setState(() {});
    // });
    final user = _authController.user.value;
    nomController = TextEditingController(text: user?.nom ?? '');
    prenomController = TextEditingController(text: user?.prenom ?? '');
    matriculeController = TextEditingController(text: user?.matricule ?? '');
    emailController = TextEditingController(text: user?.email ?? '');
    telephoneController = TextEditingController(text: user?.telephone ?? '');
    selectedFonctionId = user?.fonction_id;
    selectedEmploiId = user?.emploi_id;
    selectedRoleId = user?.role_id;
    selectedGradeId = user?.grade_id;
    selectedServiceId = user?.service_id;
    final loc = user?.localite_id;
    selectedLocaliteId = (loc == null || loc == 0) ? null : loc;
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
      await _updateProfilePicture();
    }
  }

  Future<void> _updateProfilePicture() async {
    if (_imageFile == null) {
      Get.snackbar(
        "Erreur",
        "Aucune photo sélectionnée",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      _isLoading =
          true; // si tu as un booléen _isLoading pour afficher un loader
    });

    try {
      var uri = Uri.parse('$url/update-photo'); // 🔧 adapte l’URL
      var request = http.MultipartRequest('POST', uri);
      print(request);
      // Ajouter le fichier
      request.files.add(
        await http.MultipartFile.fromPath('image', _imageFile!.path),
      );

      // ⚠️ Si besoin, ajouter le token d'authentification dans les headers
      request.headers['Authorization'] = 'Bearer ${_authController.token}';

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        // print(data['data']['image']);

        // Met à jour localement la photo
        var newImage = data['data']['image'];
        _authController.user.update((val) {
          val?.image = newImage;
        });
        // Si le backend renvoie la nouvelle URL, tu peux mettre à jour localement
        // _authController.user.value.image = data['photo_url'];

        Get.snackbar(
          "Succès",
          "Photo de profil mise à jour",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Si besoin, appelle setState ou _authController.refresh()
      } else {
        print('Erreur backend: ${response.body}');
        Get.snackbar(
          "Erreur",
          "Impossible de mettre à jour la photo",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('Exception: $e');
      Get.snackbar(
        "Erreur",
        "Une erreur est survenue",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void setLoading(bool value) {
    setState(() {
      _isLoading = value;
    });
  }

  void _saveProfile() async {
    setLoading(true);
    try {
      await _authController.updateUserRemote(
        nom: nomController.text.trim(),
        prenom: prenomController.text.trim(),
        matricule: matriculeController.text.trim(),
        email: emailController.text.trim(),
        telephone: telephoneController.text.trim(),
        fonction_id: selectedFonctionId ?? 0,
        emploi_id: selectedEmploiId ?? 0,
        role_id: selectedRoleId ?? 0,
        grade_id: selectedGradeId ?? 0,
        service_id: selectedServiceId,
        localite_id: selectedLocaliteId,
      );
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Une erreur est survenue",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setLoading(false);
    }
  }

  @override
  void dispose() {
    nomController.dispose();
    prenomController.dispose();
    matriculeController.dispose();
    emailController.dispose();
    telephoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return GestureDetector(
      // Tap outside a field to close the keyboard.
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Modifier mon profil'),
          titleTextStyle: AppTheme.font(size: 18, weight: FontWeight.w800, color: Colors.white),
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          toolbarHeight: AppBarStyle.toolbarHeight,
          systemOverlayStyle: AppBarStyle.overlay,
          shape: AppBarStyle.shape,
          flexibleSpace: AppBarStyle.background,
          actions: [
            // Second way to save, always visible at the top.
            TextButton(
              onPressed: _isLoading ? null : _saveProfile,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text(
                'Enregistrer',
                style: AppTheme.font(size: 14, weight: FontWeight.w700, color: Colors.white),
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
        // Fixed save bar: always visible, sits right above the keyboard.
        bottomNavigationBar: AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: keyboard),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: SafeArea(
              top: false,
              child: PrimaryButton(
                label: 'Enregistrer les modifications',
                icon: Icons.check_rounded,
                loading: _isLoading,
                onPressed: _isLoading ? null : _saveProfile,
              ),
            ),
          ),
        ),
        body: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            _buildPhoto(),
            const SizedBox(height: 24),
            _section('Identité', [
              _buildTextField('Nom', nomController, Icons.person_rounded),
              _buildTextField('Prénom', prenomController, Icons.person_outline_rounded),
              _buildTextField(
                'Matricule',
                matriculeController,
                CupertinoIcons.person_crop_rectangle,
              ),
            ]),
            _section('Contact', [
              _buildTextField(
                'Email',
                emailController,
                Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              _buildTextField(
                'Téléphone',
                telephoneController,
                Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                last: true,
              ),
            ]),
            _section('Carrière', [
              Obx(() => _buildServiceField()),
              Obx(
                () => _buildDropdown<Localite>(
                  'Localité',
                  selectedLocaliteId,
                  _financeController.localites,
                  (l) => l.id,
                  (l) => l.libelle,
                  (value) => setState(() => selectedLocaliteId = value),
                  Icons.location_on_outlined,
                ),
              ),
              Obx(
                () => _buildDropdown<Fonction>(
                  'Fonction',
                  selectedFonctionId,
                  _financeController.fonctions,
                  (f) => f.id,
                  (f) => f.libelle,
                  (value) => setState(() => selectedFonctionId = value),
                  Icons.work_outline_rounded,
                ),
              ),
              Obx(
                () => _buildDropdown<Emploi>(
                  'Emploi',
                  selectedEmploiId,
                  _financeController.emplois,
                  (e) => e.id,
                  (e) => e.libelle,
                  (value) => setState(() => selectedEmploiId = value),
                  Icons.badge_outlined,
                ),
              ),
              Obx(
                () => _buildDropdown<Grade>(
                  'Grade',
                  selectedGradeId,
                  _financeController.grades,
                  (f) => f.id,
                  (f) => f.libelle,
                  (value) => setState(() => selectedGradeId = value),
                  Icons.military_tech_outlined,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    return Center(
      child: GestureDetector(
        onTap: _isLoading ? null : _pickImage,
        child: Column(
          children: [
            Stack(
              children: [
                Obx(() {
                  final user = _authController.user.value;
                  return AppAvatar(
                    name: '${user?.nom ?? ''} ${user?.prenom ?? ''}',
                    image: user?.image,
                    size: 104,
                    ringColor: AppColors.primarySoft,
                    ringWidth: 4,
                  );
                }),
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const Icon(Icons.photo_camera_rounded, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Changer la photo',
              style: AppTheme.font(size: 13, weight: FontWeight.w600, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: AppTheme.font(
                size: 12,
                weight: FontWeight.w800,
                color: AppColors.muted,
              ).copyWith(letterSpacing: 0.8),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    bool last = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        // "Next" moves to the following field; the last one closes the keyboard.
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        onSubmitted: last ? (_) => FocusScope.of(context).unfocus() : null,
        // Keeps the focused field clear of the fixed save bar.
        scrollPadding: const EdgeInsets.only(bottom: 120),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 22),
          labelText: label,
          fillColor: AppColors.fill,
        ),
      ),
    );
  }

  Widget _buildDropdown<T>(
    String label,
    int? selectedId,
    List<T> items,
    int Function(T) getId,
    String Function(T) getLabel,
    Function(int?) onChanged,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DropdownButtonFormField<int>(
        isExpanded: true,
        value: items.any((item) => getId(item) == selectedId) ? selectedId : null,
        borderRadius: BorderRadius.circular(16),
        items: items
            .map(
              (item) => DropdownMenuItem<int>(
                value: getId(item),
                child: Text(
                  getLabel(item),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 22),
          labelText: label,
          fillColor: AppColors.fill,
        ),
      ),
    );
  }

  // ── Service ────────────────────────────────────────────────
  Service? get _selectedService => _authController.listeService
      .firstWhereOrNull((s) => s.id == selectedServiceId);

  Widget _buildServiceField() {
    final service = _selectedService;
    final loading = _authController.listeService.isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: loading ? null : _openServicePicker,
        child: InputDecorator(
          isEmpty: service == null,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.apartment_rounded, size: 22),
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
            labelText: 'Service',
            hintText: loading ? 'Chargement des services…' : 'Choisir mon service',
            fillColor: AppColors.fill,
          ),
          child: service == null
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      service.libelle,
                      style: AppTheme.font(size: 14, weight: FontWeight.w600),
                    ),
                    if ((service.structureController ?? '').isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          service.structureController!,
                          style: AppTheme.font(size: 12, color: AppColors.muted),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _openServicePicker() async {
    FocusScope.of(context).unfocus();
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ServicePickerSheet(
        services: _authController.listeService.toList(),
        selectedId: selectedServiceId,
      ),
    );
    if (picked != null) setState(() => selectedServiceId = picked);
  }
}

/// Liste des services avec recherche (nom du service ou structure).
class _ServicePickerSheet extends StatefulWidget {
  final List<Service> services;
  final int? selectedId;
  const _ServicePickerSheet({required this.services, this.selectedId});

  @override
  State<_ServicePickerSheet> createState() => _ServicePickerSheetState();
}

class _ServicePickerSheetState extends State<_ServicePickerSheet> {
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

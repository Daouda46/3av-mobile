import 'package:catalogue_3av/widgets/ui/ui.dart';
import 'dart:io';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
  late TextEditingController whatsappController;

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
    whatsappController = TextEditingController(text: user?.whatsapp ?? '');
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

  /// Numéro WhatsApp valide : vide (pas de numéro distinct) ou au moins
  /// 8 chiffres, avec éventuellement +, espaces, points ou tirets.
  String? _whatsappError(String value) {
    final v = value.trim();
    if (v.isEmpty) return null;
    if (!RegExp(r'^\+?[0-9 ]+$').hasMatch(v)) {
      return 'Un seul numéro : chiffres uniquement (et éventuellement + au début).';
    }
    final digits = v.replaceAll(RegExp(r'\D'), '').length;
    if (digits < 8) return 'Numéro trop court.';
    if (digits > 15) return 'Numéro trop long : saisissez un seul numéro.';
    return null;
  }

  void _saveProfile() async {
    final waError = _whatsappError(whatsappController.text);
    if (waError != null) {
      AppFeedback.error(waError, title: 'Numéro WhatsApp');
      return;
    }
    setLoading(true);
    try {
      await _authController.updateUserRemote(
        nom: nomController.text.trim(),
        prenom: prenomController.text.trim(),
        matricule: matriculeController.text.trim(),
        email: emailController.text.trim(),
        telephone: telephoneController.text.trim(),
        whatsapp: whatsappController.text.trim(),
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
    whatsappController.dispose();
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
              ),
              _buildTextField(
                'Numéro WhatsApp',
                whatsappController,
                FontAwesomeIcons.whatsapp.data,
                keyboardType: TextInputType.phone,
                last: true,
                iconColor: const Color(0xFF25D366),
                // Un seul numéro : chiffres, espaces, « + » au début ;
                // pas de « / » ni de second numéro.
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
                  _SinglePhoneFormatter(),
                ],
                helper: 'Un seul numéro, ex. 0707070707 ou +33612345678 (diaspora).',
                suffix: IconButton(
                  tooltip: 'Copier le téléphone',
                  icon: const Icon(Icons.content_copy_rounded, size: 20),
                  onPressed: () {
                    final phone = firstPhoneNumber(telephoneController.text);
                    if (phone == null) {
                      AppFeedback.info('Renseignez d\'abord votre numéro de téléphone.');
                      return;
                    }
                    // Même règle que la saisie : chiffres et « + » en tête seulement.
                    final cleaned = (phone.trim().startsWith('+') ? '+' : '') +
                        phone.replaceAll(RegExp(r'\D'), '');
                    setState(() => whatsappController.text = cleaned);
                  },
                ),
              ),
            ]),
            _section('Carrière', [
              Obx(() => _buildServiceField()),
              Obx(
                () => _buildPickerField<Localite>(
                  label: 'Localité',
                  selectedId: selectedLocaliteId,
                  items: _financeController.localites,
                  getId: (l) => l.id,
                  getLabel: (l) => l.libelle,
                  onChanged: (value) => setState(() => selectedLocaliteId = value),
                  icon: Icons.location_on_outlined,
                ),
              ),
              Obx(
                () => _buildPickerField<Fonction>(
                  label: 'Fonction',
                  selectedId: selectedFonctionId,
                  items: _financeController.fonctions,
                  getId: (f) => f.id,
                  getLabel: (f) => f.libelle,
                  onChanged: (value) => setState(() => selectedFonctionId = value),
                  icon: Icons.work_outline_rounded,
                ),
              ),
              Obx(
                () => _buildPickerField<Emploi>(
                  label: 'Emploi',
                  selectedId: selectedEmploiId,
                  items: _financeController.emplois,
                  getId: (e) => e.id,
                  getLabel: (e) => e.libelle,
                  onChanged: (value) => setState(() => selectedEmploiId = value),
                  icon: Icons.badge_outlined,
                ),
              ),
              Obx(
                () => _buildPickerField<Grade>(
                  label: 'Grade',
                  selectedId: selectedGradeId,
                  items: _financeController.grades,
                  getId: (f) => f.id,
                  getLabel: (f) => f.libelle,
                  onChanged: (value) => setState(() => selectedGradeId = value),
                  icon: Icons.military_tech_outlined,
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
    String? helper,
    Widget? suffix,
    Color? iconColor,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        // "Next" moves to the following field; the last one closes the keyboard.
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        onSubmitted: last ? (_) => FocusScope.of(context).unfocus() : null,
        // Keeps the focused field clear of the fixed save bar.
        scrollPadding: const EdgeInsets.only(bottom: 120),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 22, color: iconColor),
          suffixIcon: suffix,
          labelText: label,
          helperText: helper,
          helperMaxLines: 3,
          fillColor: AppColors.fill,
        ),
      ),
    );
  }

  /// Champ de sélection identique au champ Service : ouvre une liste
  /// avec recherche dans une feuille du bas.
  Widget _buildPickerField<T>({
    required String label,
    required int? selectedId,
    required List<T> items,
    required int Function(T) getId,
    required String Function(T) getLabel,
    required ValueChanged<int> onChanged,
    required IconData icon,
  }) {
    final selected = items.firstWhereOrNull((item) => getId(item) == selectedId);
    final loading = items.isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: loading
            ? null
            : () async {
                FocusScope.of(context).unfocus();
                final picked = await showModalBottomSheet<int>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => OptionPickerSheet(
                    title: label,
                    icon: icon,
                    options: [
                      for (final item in items) (id: getId(item), label: getLabel(item)),
                    ],
                    selectedId: selectedId,
                  ),
                );
                if (picked != null) onChanged(picked);
              },
        child: InputDecorator(
          isEmpty: selected == null,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 22),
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
            fillColor: AppColors.fill,
          ),
          child: selected == null
              ? null
              : Text(
                  getLabel(selected),
                  style: AppTheme.font(size: 14, weight: FontWeight.w600),
                ),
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
      builder: (_) => ServicePickerSheet(
        services: _authController.listeService.toList(),
        selectedId: selectedServiceId,
      ),
    );
    if (picked != null) setState(() => selectedServiceId = picked);
  }
}

/// Garde un seul numéro de téléphone : « + » seulement en tête,
/// pas d'espaces doublés, 15 chiffres au plus (norme internationale E.164).
class _SinglePhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    final plus = text.startsWith('+');
    var body = text.replaceAll('+', '').replaceAll(RegExp(r' {2,}'), ' ');
    if (plus) body = body.trimLeft();
    final cleaned = (plus ? '+' : '') + body;
    final digits = cleaned.replaceAll(RegExp(r'\D'), '').length;
    if (digits > 15) return oldValue;
    if (cleaned == text) return newValue;
    return TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(offset: cleaned.length),
    );
  }
}

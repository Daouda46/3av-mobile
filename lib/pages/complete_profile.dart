import 'package:catalogue_3av/widgets/ui/ui.dart';
import 'package:catalogue_3av/controllers/auth_controller.dart';
import 'package:catalogue_3av/controllers/finance_controller.dart';
import 'package:catalogue_3av/widgets/navbar_roots.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CompleteProfil extends StatefulWidget {
  const CompleteProfil({Key? key}) : super(key: key);

  @override
  State<CompleteProfil> createState() => _CompleteProfilState();
}

class _CompleteProfilState extends State<CompleteProfil> {
  // ============================================================
  // CONTROLLERS
  // ============================================================

  final AuthentificationController authController = Get.find();
  final FinanceController financeController = Get.put(FinanceController());

  // ============================================================
  // VARIABLES
  // ============================================================

  // false = CF Central
  // true  = CF Local
  bool isCfLocal = false;

  String? selectedService;
  String? selectedLocalite;

  int? selecteLocaliteId;
  int? selectedServiceId;
  int? selectedFonctionId;
  int? selectedEmploiId;
  int? selectedGradeId;
  bool _isLoading = false;
  final TextEditingController numeroController = TextEditingController();
  late TextEditingController nomController;
  late TextEditingController prenomController;
  late TextEditingController matriculeController;
  late TextEditingController sectionController;

  // ============================================================
  // INITIALISATION
  // ============================================================

  @override
  void initState() {
    super.initState();

    final user = authController.user.value;

    if (user != null) {
      numeroController.text = user.telephone ?? '';
      nomController = TextEditingController(text: user.nom ?? '');
      prenomController = TextEditingController(text: user?.prenom ?? '');
      matriculeController = TextEditingController(text: user?.matricule ?? '');
      sectionController = TextEditingController(text: user?.section ?? '');
      selectedServiceId = user.service_id;
      selecteLocaliteId = user.localite_id;
      selectedFonctionId = user.fonction_id;
      selectedEmploiId = user.emploi_id;
      selectedGradeId = user.grade_id;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      financeController.getListeEmplois();
      financeController.getListeFonctions();
      financeController.getListeLocalite();
      financeController.getListeGrades();
      authController.getListeService();
    });
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    numeroController.dispose();
    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F8),

      // ========================================================
      // APP BAR
      // ========================================================
      appBar: AppBar(
        elevation: 0,
backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: AppBarStyle.toolbarHeight,
        systemOverlayStyle: AppBarStyle.overlay,
        shape: AppBarStyle.shape,
        flexibleSpace: AppBarStyle.background,
        title: const Text("Compléter mon profil"),
        titleTextStyle: AppTheme.font(size: 18, weight: FontWeight.w800, color: Colors.white),
      ),

      // ========================================================
      // BODY
      // ========================================================
      body: Obx(() {
        final user = authController.user.value;

        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),

            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // ==================================================
                // HEADER
                // ==================================================
                _buildHeader(user),

                const SizedBox(height: 25),

                // ==================================================
                // INFORMATIONS PERSONNELLES
                // ==================================================
                _buildSectionTitle(
                  icon: Icons.person_outline,
                  title: "Informations personnelles",
                ),

                const SizedBox(height: 12),

                _buildReadOnlyField(
                  label: "Nom et prénom",
                  value: "${user.nom} ${user.prenom}",
                  icon: Icons.person_outline,
                ),

                const SizedBox(height: 12),

                _buildReadOnlyField(
                  label: "Matricule",
                  value: user.matricule ?? "",
                  icon: Icons.badge_outlined,
                ),

                const SizedBox(height: 25),

                // ==================================================
                // TYPE CF
                // ==================================================
                _buildSectionTitle(
                  icon: Icons.account_balance_outlined,
                  title: "Type de contrôle financier",
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    // ------------------------------------------------
                    // CF CENTRAL
                    // ------------------------------------------------
                    Expanded(
                      child: _buildCfChoice(
                        title: "CF Central",
                        icon: Icons.account_balance_outlined,
                        selected: !isCfLocal,
                        onTap: () {
                          setState(() {
                            isCfLocal = false;
                            selectedLocalite = null;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    // ------------------------------------------------
                    // CF LOCAL
                    // ------------------------------------------------
                    Expanded(
                      child: _buildCfChoice(
                        title: "CF Local",
                        icon: Icons.location_city_outlined,
                        selected: isCfLocal,

                        onTap: () {
                          setState(() {
                            isCfLocal = true;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // ==================================================
                // SERVICE
                // ==================================================
                _buildSectionTitle(
                  icon: Icons.business_outlined,
                  title: "Service",
                ),

                const SizedBox(height: 12),

                Obx(
                  () => _buildDropdown(
                    label: "Sélectionner le service",
                    selectedValue: selectedServiceId,
                    items: authController.listeService,
                    getId: (service) => service.id,
                    getLabel: (service) => service.libelle,
                    onChanged: (value) {
                      setState(() {
                        selectedServiceId = value;
                      });
                    },
                    icon: Icons.business_outlined,
                  ),
                ),

                // ==================================================
                // LOCALITE
                // ==================================================
                if (isCfLocal) ...[
                  const SizedBox(height: 25),

                  _buildSectionTitle(
                    icon: Icons.location_on_outlined,
                    title: "Localité",
                  ),

                  const SizedBox(height: 12),

                  Obx(
                    () => _buildDropdown(
                      label: "Sélectionner la localité",
                      selectedValue: selecteLocaliteId,
                      items: financeController.localites,
                      getId: (localite) => localite.id,
                      getLabel: (localite) => localite.libelle,
                      onChanged: (value) {
                        setState(() {
                          selecteLocaliteId = value;
                        });
                      },
                      icon: Icons.location_on_outlined,
                    ),
                  ),
                ],

                const SizedBox(height: 25),

                // ==================================================
                // INFORMATIONS PROFESSIONNELLES
                // ==================================================
                _buildSectionTitle(
                  icon: Icons.work_outline,
                  title: "Informations professionnelles",
                ),

                const SizedBox(height: 12),

                // --------------------------------------------------
                // FONCTION
                // --------------------------------------------------
                Obx(
                  () => _buildDropdown(
                    label: "Fonction",
                    selectedValue: selectedFonctionId,
                    items: financeController.fonctions,
                    getId: (fonction) => fonction.id,
                    getLabel: (fonction) => fonction.libelle,
                    onChanged: (value) {
                      setState(() {
                        selectedFonctionId = value;
                      });
                    },
                    icon: Icons.work_outline,
                  ),
                ),

                const SizedBox(height: 12),

                // --------------------------------------------------
                // EMPLOI
                // --------------------------------------------------
                Obx(
                  () => _buildDropdown(
                    label: "Emploi",
                    selectedValue: selectedEmploiId,
                    items: financeController.emplois,
                    getId: (emploi) => emploi.id,
                    getLabel: (emploi) => emploi.libelle,
                    onChanged: (value) {
                      setState(() {
                        selectedEmploiId = value;
                      });
                    },
                    icon: Icons.badge_outlined,
                  ),
                ),

                const SizedBox(height: 12),

                // --------------------------------------------------
                // GRADE
                // --------------------------------------------------
                Obx(
                  () => _buildDropdown(
                    label: "Grade",
                    selectedValue: selectedGradeId,
                    items: financeController.grades,
                    getId: (grade) => grade.id,
                    getLabel: (grade) => grade.libelle,
                    onChanged: (value) {
                      setState(() {
                        selectedGradeId = value;
                      });
                    },
                    icon: Icons.workspace_premium_outlined,
                  ),
                ),

                const SizedBox(height: 25),

                // ==================================================
                // CONTACT
                // ==================================================
                _buildSectionTitle(
                  icon: Icons.phone_outlined,
                  title: "Contact",
                ),

                const SizedBox(height: 12),

                _buildPhoneField(),

                const SizedBox(height: 30),

                // ==================================================
                // BOUTON ENREGISTRER
                // ==================================================
                _buildSaveButton(),

                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(dynamic user) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Row(
        children: [
          // Avatar
          Container(
            width: 58,
            height: 58,

            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(16),
            ),

            child: const Icon(Icons.person, size: 32, color: AppColors.success),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  "Bienvenue",
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),

                const SizedBox(height: 4),

                Text(
                  "${user.nom} ${user.prenom}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF263238),
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  user.matricule ?? "",
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TITRE SECTION
  // ============================================================

  Widget _buildSectionTitle({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.success),

        const SizedBox(width: 8),

        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF263238),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CHAMP READ ONLY
  // ============================================================

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return TextFormField(
      initialValue: value,
      readOnly: true,

      decoration: InputDecoration(
        labelText: label,

        prefixIcon: Icon(icon, color: Colors.grey.shade600),

        filled: true,
        fillColor: Colors.grey.shade100,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
      ),
    );
  }

  // ============================================================
  // CHOIX CF CENTRAL / CF LOCAL
  // ============================================================

  Widget _buildCfChoice({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),

        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),

        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE8F5E9) : Colors.white,

          borderRadius: BorderRadius.circular(14),

          border: Border.all(
            color: selected ? AppColors.success : Colors.grey.shade300,

            width: selected ? 1.5 : 1,
          ),

          boxShadow: [
            if (!selected)
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
          ],
        ),

        child: Row(
          children: [
            Icon(
              icon,
              size: 21,

              color: selected ? AppColors.success : Colors.grey.shade600,
            ),

            const SizedBox(width: 7),

            Expanded(
              child: Text(
                title,

                style: TextStyle(
                  fontSize: 13,

                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,

                  color:
                      selected
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFF424242),
                ),
              ),
            ),

            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,

              size: 19,

              color: selected ? AppColors.success : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // DROPDOWN GENERIQUE
  // ============================================================

  Widget _buildDropdown<T>({
    required String label,
    required int? selectedValue,
    required List<T> items,
    required int Function(T) getId,
    required String Function(T) getLabel,
    required Function(int?) onChanged,
    required IconData icon,
  }) {
    // Vérifie que la valeur sélectionnée existe réellement
    // dans la liste récupérée depuis l'API.
    final bool selectedExists =
        selectedValue != null &&
        items.any((item) => getId(item) == selectedValue);

    return DropdownButtonFormField<int>(
      value: selectedExists ? selectedValue : null,

      isExpanded: true,

      decoration: InputDecoration(
        labelText: label,

        prefixIcon: Icon(icon, color: AppColors.success),

        filled: true,
        fillColor: Colors.white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.success, width: 1.5),
        ),
      ),

      items:
          items.map((item) {
            return DropdownMenuItem<int>(
              value: getId(item),

              child: Text(getLabel(item), overflow: TextOverflow.ellipsis),
            );
          }).toList(),

      onChanged: (value) {
        onChanged(value);
      },
    );
  }

  // ============================================================
  // TELEPHONE
  // ============================================================

  Widget _buildPhoneField() {
    return TextFormField(
      controller: numeroController,

      keyboardType: TextInputType.phone,

      decoration: InputDecoration(
        labelText: "Numéro de téléphone",
        hintText: " 0700000000/0506465847",

        prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.success),

        filled: true,
        fillColor: Colors.white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.success, width: 1.5),
        ),
      ),
    );
  }

  // ============================================================
  // BOUTON ENREGISTRER
  // ============================================================

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,

      child: ElevatedButton(
        onPressed: enregistrerProfil,

        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
          foregroundColor: Colors.white,

          elevation: 0,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),

        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(Icons.check_circle_outline, size: 21),

            SizedBox(width: 8),

            Text(
              "Enregistrer",

              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ENREGISTREMENT
  // ============================================================
  void setLoading(bool value) {
    setState(() {
      _isLoading = value;
    });
  }

  void enregistrerProfil() async {
    final user = authController.user.value;

    // ----------------------------------------------------------
    // UTILISATEUR
    // ----------------------------------------------------------

    if (user == null) {
      Get.snackbar(
        "Erreur",
        "Utilisateur non connecté",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      return;
    }

    // ----------------------------------------------------------
    // SERVICE
    // ----------------------------------------------------------
    print("affiche service $selectedServiceId");
    if (selectedServiceId == null) {
      Get.snackbar(
        "Attention",
        "Veuillez sélectionner un service",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      return;
    }

    // ----------------------------------------------------------
    // LOCALITÉ
    // ----------------------------------------------------------

    // if (!isCfLocal) {
    //   Get.snackbar(
    //     "Attention",
    //     "Veuillez sélectionner une localité",
    //     backgroundColor: Colors.orange,
    //     colorText: Colors.white,
    //   );

    //   return;
    // }

    // ----------------------------------------------------------
    // FONCTION
    // ----------------------------------------------------------

    if (selectedFonctionId == null) {
      Get.snackbar(
        "Attention",
        "Veuillez sélectionner une fonction",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      return;
    }
    if (selectedServiceId == null) {
      Get.snackbar(
        "Attention",
        "Veuillez sélectionner un service",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      return;
    }

    // ----------------------------------------------------------
    // EMPLOI
    // ----------------------------------------------------------

    if (selectedEmploiId == null) {
      Get.snackbar(
        "Attention",
        "Veuillez sélectionner un emploi",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      return;
    }

    // ----------------------------------------------------------
    // GRADE
    // ----------------------------------------------------------

    if (selectedGradeId == null) {
      Get.snackbar(
        "Attention",
        "Veuillez sélectionner un grade",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      return;
    }

    // ----------------------------------------------------------
    // TELEPHONE
    // ----------------------------------------------------------

    if (numeroController.text.trim().isEmpty) {
      Get.snackbar(
        "Attention",
        "Veuillez renseigner votre numéro",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      return;
    }

    // ----------------------------------------------------------
    // DONNÉES
    // ----------------------------------------------------------

    setLoading(true);
    try {
      await authController.completeProfile(
        nom: nomController.text.trim(),
        prenom: prenomController.text.trim(),
        matricule: matriculeController.text.trim(),
        section: sectionController.text.trim(),
        telephone: numeroController.text.trim(),
        service_id: selectedServiceId ?? 0,
        fonction_id: selectedFonctionId ?? 0,
        emploi_id: selectedEmploiId ?? 0,
        localite_id: selecteLocaliteId ?? 0,
        grade_id: selectedGradeId ?? 0,
        first_connexion: 1,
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
    // ----------------------------------------------------------
    // DEBUG
    // ----------------------------------------------------------

    print("=================================");
    print("MISE À JOUR DU PROFIL");
    print("=================================");
    print("=================================");

    // ----------------------------------------------------------
    // APPEL API
    // ----------------------------------------------------------

    // Exemple :
    //
    // authController.updateProfil(data);
    //
    // Après succès :
    //
    Get.offAll(() => NavBarRoots());
  }
}

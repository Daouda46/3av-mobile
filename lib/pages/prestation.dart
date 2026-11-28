import 'package:catalogue_3av/widgets/ui/ui.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../constants/constants.dart';
import '../controllers/finance_controller.dart';
import '../model/prestation.dart';
import '../model/type_prestation.dart';

class PrestationsScreen extends StatefulWidget {
  const PrestationsScreen({Key? key}) : super(key: key);

  @override
  _PrestationsScreenState createState() => _PrestationsScreenState();
}

class _PrestationsScreenState extends State<PrestationsScreen> with SingleTickerProviderStateMixin {
  // final FinanceController _financeController = Get.find<FinanceController>();
  final FinanceController _financeController = Get.put(
    FinanceController(),
    permanent: false, // ou true selon ton besoin
  );
  bool _showForm = false;
  bool _isLoading = false;
  bool _isPageLoading = true;

  final _formKey = GlobalKey<FormState>();
  TypePrestation? _selectedType;
  final _descriptionController = TextEditingController();
  File? _selectedFile;
  String? _selectedFileName;

  // Animation
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    setState(() => _isPageLoading = true);
    await Future.wait([
      _financeController.getListePrestation(),
      _financeController.getTypePrestation(),
    ]);
    setState(() => _isPageLoading = false);
    _animationController.forward();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void setLoading(bool value) {
    setState(() => _isLoading = value);
  }

  Future<void> _joindreFichier() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (result != null && result.files.single.path != null) {
        final file = result.files.single;
        setState(() {
          _selectedFile = File(file.path!);
          _selectedFileName = file.name;
        });
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de sélectionner le fichier',
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedFile == null) {
      Get.snackbar(
        "Erreur",
        "Veuillez joindre un fichier",
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    setLoading(true);
    try {
      await _financeController.enregistrerPrestation(
        type_prestation_id: _selectedType!.id,
        observation: _descriptionController.text.trim(),
        fichier: _selectedFile!,
      );

      setState(() {
        _showForm = false;
        _selectedFile = null;
        _selectedFileName = null;
        _selectedType = null;
        _descriptionController.clear();
      });

      Get.snackbar(
        "✅ Succès",
        "Demande envoyée avec succès",
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        "❌ Erreur",
        "Une erreur est survenue lors de l'envoi",
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      setLoading(false);
    }
  }

  Future<void> _downloadAndOpenFile(String relativePath) async {
    try {
      final fullUrl = '$imageUrl/$relativePath';
      final dir = await getTemporaryDirectory();
      final fileName = relativePath.split('/').last;
      final filePath = '${dir.path}/$fileName';
      final file = File(filePath);

      if (!await file.exists()) {
        final response = await http.get(Uri.parse(fullUrl));
        if (response.statusCode == 200) {
          await file.writeAsBytes(response.bodyBytes);
        } else {
          throw Exception('Erreur HTTP: ${response.statusCode}');
        }
      }

      if (file.path.endsWith('.jpg') ||
          file.path.endsWith('.jpeg') ||
          file.path.endsWith('.png')) {
        // Aperçu image en pleine page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(
                title: const Text('Aperçu image'),
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              backgroundColor: Colors.black,
              body: Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Image.file(file),
                ),
              ),
            ),
          ),
        );
      } else {
        final result = await OpenFile.open(file.path);
        if (result.type != ResultType.done) {
          Get.snackbar(
            "Erreur",
            "Impossible d'ouvrir le fichier",
            backgroundColor: Colors.red.shade400,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Une erreur est survenue lors de l'ouverture du fichier",
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    }
  }

  // ===== STATUT HELPER =====
  Map<String, dynamic> _getStatusInfo(String statut) {
    switch (statut) {
      case '2':
        return {
          'label': 'Approuvé',
          'color': Colors.green.shade400,
          'icon': Icons.check_circle_rounded,
          'bgColor': Colors.green.shade50,
        };
      case '1':
        return {
          'label': 'En cours',
          'color': Colors.orange.shade400,
          'icon': Icons.hourglass_top_rounded,
          'bgColor': Colors.orange.shade50,
        };
      default:
        return {
          'label': 'Réjeté',
          'color': Colors.red.shade400,
          'icon': Icons.cancel_rounded,
          'bgColor': Colors.red.shade50,
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : AppColors.background,
      appBar: _buildAppBar(isDark),
      body: Stack(
        children: [
          if (_isPageLoading)
            _buildShimmerLoading()
          else
            FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: _buildContent(isDark),
              ),
            ),
          if (_showForm) _buildFormModal(isDark),
          if (_isLoading) _buildLoadingOverlay(),
        ],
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
            'Mes Prestations',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          Obx(() {
            final count = _financeController.listePrestation.length;
            return Text(
              '$count demande${count > 1 ? 's' : ''}',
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
      backgroundColor: Colors.transparent,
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
              child: const Icon(Icons.add_rounded, size: 24),
            ),
            onPressed: () => setState(() => _showForm = true),
            splashRadius: 28,
          ),
        ),
      ],
    );
  }

  // ===== CONTENT =====
  Widget _buildContent(bool isDark) {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final prestations = _financeController.listePrestation;
          
          if (prestations.isEmpty) {
            return _buildEmptyState(isDark);
          }

          return AnimationLimiter(
            child: Column(
              children: AnimationConfiguration.toStaggeredList(
                duration: const Duration(milliseconds: 300),
                childAnimationBuilder: (widget) => SlideAnimation(
                  horizontalOffset: 30,
                  child: FadeInAnimation(
                    child: widget,
                  ),
                ),
                children: prestations.map((prestation) => 
                  _buildPrestationCard(prestation, isDark)
                ).toList(),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ===== PRESTATION CARD =====
  Widget _buildPrestationCard(Prestation prestation, bool isDark) {
    final statusInfo = _getStatusInfo(prestation.statut);
    final formattedDate = prestation.datePrestation != null
        ? DateFormat('dd/MM/yyyy').format(prestation.datePrestation!)
        : 'Date non précisée';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark 
              ? Colors.black.withOpacity(0.3) 
              : AppColors.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showPrestationDetails(prestation),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade100,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    // Icône de type
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: statusInfo['color'].withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: statusInfo['color'],
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            prestation.libelle,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.ink,
                              letterSpacing: -0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            formattedDate,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Statut
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusInfo['color'].withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: statusInfo['color'].withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            statusInfo['icon'],
                            size: 14,
                            color: statusInfo['color'],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            statusInfo['label'],
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: statusInfo['color'],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Montant
                Row(
                  children: [
                    // Icon(
                    //   Icons.attach_money_rounded,
                    //   size: 18,
                    //   color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    // ),
                    const SizedBox(width: 4),
                    Text(
                    '${NumberFormat('#,##0').format(prestation.montant)} FCFA',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.ink,
                      ),
                    ),
                    const Spacer(),
                    // Fichier
                    if (prestation.fichier != null && prestation.fichier!.isNotEmpty)
                      GestureDetector(
                        onTap: () => _downloadAndOpenFile(prestation.fichier!),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.15),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.attach_file_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Pièce jointe',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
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

  // ===== DETAILS PRESTATION (Bottom Sheet) =====
  void _showPrestationDetails(Prestation prestation) {
    final statusInfo = _getStatusInfo(prestation.statut);
    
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
            initialChildSize: 0.7,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            expand: false,
            builder: (context, scrollController) => SingleChildScrollView(
              controller: scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: statusInfo['color'].withOpacity(0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.receipt_long_rounded,
                                color: statusInfo['color'],
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    prestation.libelle,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  Text(
                                    'Demande du ${DateFormat('dd/MM/yyyy').format(prestation.datePrestation!)}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Statut détaillé
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: statusInfo['bgColor'],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: statusInfo['color'].withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                statusInfo['icon'],
                                color: statusInfo['color'],
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Statut actuel',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                    Text(
                                      statusInfo['label'],
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: statusInfo['color'],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Infos détaillées
                        _detailInfoRow(
                          Icons.attach_money_rounded,
                          'Montant',
                          '${NumberFormat('#,##0').format(prestation.montant)} FCFA',
                        ),
                        // const Divider(),
                        // _detailInfoRow(
                        //   Icons.description_rounded,
                        //   'Description',
                        //   prestation.observation ?? 'Aucune description',
                        // ),
                        const Divider(),
                        _detailInfoRow(
                          Icons.calendar_today_rounded,
                          'Date de création',
                          DateFormat('dd/MM/yyyy').format(prestation.datePrestation!),
                        ),
                        if (prestation.fichier != null && prestation.fichier!.isNotEmpty) ...[
                          const Divider(),
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.attach_file_rounded,
                                color: AppColors.primary,
                              ),
                            ),
                            title: Text(
                              'Pièce jointe',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.grey,
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              _downloadAndOpenFile(prestation.fichier!);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: Colors.grey.shade600),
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
                    color: Colors.grey.shade500,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== FORM MODAL =====
  Widget _buildFormModal(bool isDark) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      color: Colors.black54,
      child: Center(
        child: SingleChildScrollView(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Nouvelle demande',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.ink,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade400,
                        ),
                        onPressed: () => setState(() {
                          _showForm = false;
                          _selectedFile = null;
                          _selectedFileName = null;
                          _selectedType = null;
                          _descriptionController.clear();
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Type de prestation
                  DropdownButtonFormField<TypePrestation>(
                    value: _selectedType,
                    dropdownColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                    items: _financeController.listeTypePrestation.map((type) {
                      return DropdownMenuItem<TypePrestation>(
                        value: type,
                        child: Text(
                          type.libelle,
                          style: GoogleFonts.plusJakartaSans(
                            color: isDark ? Colors.white : AppColors.ink,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedType = value),
                    decoration: InputDecoration(
                      labelText: 'Type de prestation',
                      labelStyle: GoogleFonts.plusJakartaSans(
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
                        ),
                      ),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade50,
                      prefixIcon: const Icon(Icons.category_rounded),
                      prefixIconColor: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    validator: (value) => value == null 
                      ? 'Veuillez sélectionner un type' 
                      : null,
                  ),
                  const SizedBox(height: 16),
                  
                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    style: GoogleFonts.plusJakartaSans(
                      color: isDark ? Colors.white : AppColors.ink,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Description',
                      labelStyle: GoogleFonts.plusJakartaSans(
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
                        ),
                      ),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade50,
                      prefixIcon: const Icon(Icons.description_rounded),
                      prefixIconColor: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    validator: (value) => 
                      value == null || value.isEmpty 
                        ? 'Veuillez entrer une description' 
                        : null,
                  ),
                  const SizedBox(height: 16),
                  
                  // File picker
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade50,
                    ),
                    child: ListTile(
                      leading: Icon(
                        Icons.attach_file_rounded,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                      title: Text(
                        _selectedFileName ?? 'Joindre un fichier (PDF, JPG, PNG)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: _selectedFileName != null
                            ? isDark ? Colors.white : AppColors.ink
                            : isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                        ),
                      ),
                      trailing: _selectedFile != null
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, color: Colors.red, size: 18),
                            onPressed: () => setState(() {
                              _selectedFile = null;
                              _selectedFileName = null;
                            }),
                          )
                        : null,
                      onTap: _joindreFichier,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() {
                            _showForm = false;
                            _selectedFile = null;
                            _selectedFileName = null;
                            _selectedType = null;
                            _descriptionController.clear();
                          }),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Annuler',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Envoyer',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w600,
                            ),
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
      ),
    );
  }

  // ===== EMPTY STATE =====
  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 100),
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
                Icons.receipt_long_rounded,
                size: 60,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Aucune prestation',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.grey.shade300 : AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Commencez par créer votre première demande',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => setState(() => _showForm = true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                'Nouvelle demande',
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

  // ===== SHIMMER LOADING =====
  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (context, index) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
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
                          width: 120,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 80,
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
                    width: 60,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: 100,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== LOADING OVERLAY =====
  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
              const SizedBox(height: 12),
              Text(
                'Envoi en cours...',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
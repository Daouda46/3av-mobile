import 'dart:io';

import 'package:catalogue_3av/widgets/finance/firstEmprunt.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../controllers/finance_controller.dart';
import '../model/mode_paiement.dart';
import '../widgets/finance/globalSummary.dart';
import '../widgets/finance/loanRepayement.dart';

class MemberLoansScreen extends StatefulWidget {
  const MemberLoansScreen({super.key});

  @override
  _MemberLoansScreenState createState() => _MemberLoansScreenState();
}

class _MemberLoansScreenState extends State<MemberLoansScreen>
    with SingleTickerProviderStateMixin {
  final FinanceController _financeController = Get.put(FinanceController());
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _financeController.getListePret();
      _financeController.getListeRemboursement();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF8FAFC),
      appBar: _buildAppBar(isDark),
      body: _buildBody(isDark),
    );
  }

  // ===== APP BAR =====
  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mes Finances',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          Obx(() {
            final count = _financeController.listePret.length;
            return Text(
              '$count prêt${count > 1 ? 's' : ''} en cours',
              style: GoogleFonts.inter(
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
      backgroundColor: const Color(0xFF6C63FF),
      foregroundColor: Colors.white,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: const Color(0xFF6C63FF),
            unselectedLabelColor: Colors.white.withOpacity(0.7),
            labelStyle: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            onTap: (index) {
              if (index == 0) {
                _showLoanFormModal();
              }
            },
            tabs: const [
              Tab(
                icon: Icon(Icons.list_alt_rounded, size: 18),
                text: 'Demandes',
              ),
              Tab(
                icon: Icon(Icons.payment_rounded, size: 18),
                text: 'Paiements',
              ),
              Tab(
                icon: Icon(Icons.analytics_rounded, size: 18),
                text: 'Stats',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== BODY =====
  Widget _buildBody(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF8FAFC),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildLoansTab(isDark),
          _buildRepaymentsTab(isDark),
          _buildStatsTab(isDark),
        ],
      ),
    );
  }

  // ===== LOANS TAB =====
  Widget _buildLoansTab(bool isDark) {
    return Obx(() {
      if (_financeController.isLoading.value) {
        return _buildShimmerLoading();
      }

      if (_financeController.listePret.isEmpty) {
        return _buildEmptyState(isDark);
      }

      return RefreshIndicator(
        onRefresh: _financeController.getListePret,
        color: const Color(0xFF6C63FF),
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: FirstEmprunt(pretList: _financeController.listePret),
        ),
      );
    });
  }

  // ===== REPAYMENTS TAB =====
  Widget _buildRepaymentsTab(bool isDark) {
    return Obx(() {
      if (_financeController.remboursements.isEmpty) {
        return _buildEmptyRepaymentsState(isDark);
      }
      return LoanRepaymentScreen(
        remboursementList: _financeController.remboursements,
      );
    });
  }

  // ===== STATS TAB =====
  Widget _buildStatsTab(bool isDark) {
    return Obx(() {
      if (_financeController.remboursements.isEmpty) {
        return _buildEmptyStatsState(isDark);
      }
      return GlobalSummary(
        remboursementList: _financeController.remboursements,
      );
    });
  }

  // ===== EMPTY STATES =====
  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.money_off_rounded,
              size: 50,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Aucun prêt enregistré",
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.grey.shade300 : const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Cliquez sur l'onglet Demandes pour faire une demande",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              _tabController.animateTo(0);
              _showLoanFormModal();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.add_rounded),
            label: Text(
              'Nouvelle demande',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyRepaymentsState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.payment_rounded,
            size: 60,
            color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            "Aucun remboursement",
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.grey.shade300 : const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Aucun remboursement effectué pour le moment",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStatsState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.analytics_rounded,
            size: 60,
            color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            "Aucune statistique",
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.grey.shade300 : const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Aucune statistique disponible pour le moment",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  // ===== SHIMMER LOADING =====
  Widget _buildShimmerLoading() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 100,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 14,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 80,
                      height: 10,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== SHOW LOAN FORM =====
  void _showLoanFormModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const _LoanFormModal(),
    );
  }
}

// ============================================================
// LOAN FORM MODAL - PREMIUM VERSION
// ============================================================
class _LoanFormModal extends StatefulWidget {
  const _LoanFormModal({super.key});

  @override
  State<_LoanFormModal> createState() => _LoanFormModalState();
}

class _LoanFormModalState extends State<_LoanFormModal> {
  final _financeController = Get.find<FinanceController>();
  final _formKey = GlobalKey<FormState>();

  final _montantController = TextEditingController();
  final _contactController = TextEditingController();

  File? _selectedFile;
  String _selectedPayment = 'ORANGE CI';
  int _selectedTrimestre = 1;
  int _calculatedInterest = 0;
  int _totalAmount = 0;
  double _amountPerTerm = 0;
  bool _isSubmitting = false;

  static const int _maxLoanAmount = 500000;
  static const double _interestRate = 0.07;

  @override
  void dispose() {
    _montantController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  bool get _isPhoneFieldEnabled => _selectedPayment != 'CASH';

  String _getPhoneHint() {
    switch (_selectedPayment) {
      case 'MTN CI':
        return 'Ex: 05XXXXXXXX';
      case 'ORANGE CI':
        return 'Ex: 07XXXXXXXX';
      case 'MOOV CI':
        return 'Ex: 01XXXXXXXX';
      case 'WAVE':
        return 'Ex: XXXXXXXXXXXX';
      default:
        return '';
    }
  }

  String? _getPhonePrefix() {
    switch (_selectedPayment) {
      case 'MTN CI':
        return '05';
      case 'ORANGE CI':
        return '07';
      case 'MOOV CI':
        return '01';
      default:
        return null;
    }
  }

  void _updateCalculations(String value) {
    final input = int.tryParse(value.replaceAll(' ', '')) ?? 0;
    setState(() {
      _calculatedInterest = (input * _interestRate).round();
      _totalAmount = input + _calculatedInterest;
      _amountPerTerm = _totalAmount / _selectedTrimestre;
    });
  }

  Future<void> _joindreFichier() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (result != null && result.files.single.path != null) {
        setState(() {
          _selectedFile = File(result.files.single.path!);
        });
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de sélectionner le fichier',
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  Future<void> _submitLoan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedFile == null) {
      Get.snackbar(
        "Erreur",
        "Veuillez joindre votre relevé de solde",
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final montant = double.tryParse(_montantController.text) ?? 0;

      final result = await _financeController.enregistrerPret(
        montant: montant,
        trimestre: _selectedTrimestre,
        montantTotal: _totalAmount,
        modePaiement: _selectedPayment,
        contact: _contactController.text,
        fichier: _selectedFile!,
      );

      if (!mounted) return;

      if (result) {
        Navigator.pop(context);
        await _financeController.getListePret();
        _clearForm();
        Get.snackbar(
          '✅ Succès',
          'Demande de prêt envoyée avec succès!',
          backgroundColor: Colors.green.shade400,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        Get.snackbar(
          '❌ Erreur',
          'Échec de l\'enregistrement',
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.snackbar(
        '❌ Erreur',
        'Erreur: ${e.toString()}',
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _clearForm() {
    _montantController.clear();
    _contactController.clear();
    _selectedFile = null;
    setState(() {
      _calculatedInterest = 0;
      _totalAmount = 0;
      _amountPerTerm = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 12,
          left: 20,
          right: 20,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.attach_money_rounded,
                        color: Color(0xFF6C63FF),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Nouvelle demande de prêt",
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Montant max
                _buildMaxAmountField(isDark),
                const SizedBox(height: 12),
                
                // Montant
                _buildMontantField(isDark),
                const SizedBox(height: 12),
                
                // Intérêt
                _buildInterestField(isDark),
                const SizedBox(height: 16),
                
                // Trimestre
                _buildTrimestreSelector(isDark),
                const SizedBox(height: 12),
                
                // Remboursement par trimestre
                _buildAmountPerTermField(isDark),
                const SizedBox(height: 16),
                
                // Mode de paiement
                _buildPaymentMethodSelector(isDark),
                const SizedBox(height: 12),
                
                // Contact
                _buildContactField(isDark),
                const SizedBox(height: 16),
                
                // File picker
                _buildFilePickerButton(isDark),
                const SizedBox(height: 20),
                
                // Submit
                _buildSubmitButton(isDark),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===== FORM FIELDS =====
  Widget _buildMaxAmountField(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              Icons.info_rounded,
              size: 20,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Montant maximum',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    NumberFormat('#,##0').format(_maxLoanAmount),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.orange.shade200,
                ),
              ),
              child: Text(
                'FCFA',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.orange.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMontantField(bool isDark) {
    return TextFormField(
      controller: _montantController,
      keyboardType: TextInputType.number,
      style: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : const Color(0xFF1E293B),
      ),
      decoration: InputDecoration(
        labelText: 'Montant à emprunter (FCFA)',
        labelStyle: GoogleFonts.inter(
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
        ),
        prefixIcon: const Icon(Icons.attach_money_rounded),
        prefixIconColor: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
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
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF6C63FF),
            width: 2,
          ),
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade50,
      ),
      onChanged: _updateCalculations,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer un montant';
        }
        final montant = int.tryParse(value.replaceAll(' ', ''));
        if (montant == null || montant <= 0) {
          return 'Montant invalide';
        }
        if (montant > _maxLoanAmount) {
          return 'Le montant ne peut pas dépasser ${NumberFormat('#,##0').format(_maxLoanAmount)} FCFA';
        }
        return null;
      },
    );
  }

  Widget _buildInterestField(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              Icons.trending_up_rounded,
              size: 20,
              color: const Color(0xFF6C63FF),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Taux d'intérêt (7%)",
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    _calculatedInterest > 0
                        ? NumberFormat('#,##0').format(_calculatedInterest)
                        : '0',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'FCFA',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF6C63FF),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrimestreSelector(bool isDark) {
    const trimestres = [1, 2];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nombre de trimestres',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: trimestres.map((value) {
            final isSelected = _selectedTrimestre == value;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedTrimestre = value;
                    _amountPerTerm = _totalAmount / _selectedTrimestre;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF6C63FF)
                        : (isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade100),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF6C63FF)
                          : (isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$value',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                        ),
                      ),
                      Text(
                        'Trimestre${value > 1 ? 's' : ''}',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: isSelected 
                              ? Colors.white.withOpacity(0.8)
                              : (isDark ? Colors.grey.shade500 : Colors.grey.shade500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAmountPerTermField(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 20,
              color: Colors.green.shade400,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Remboursement par trimestre',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    _amountPerTerm > 0
                        ? NumberFormat('#,##0').format(_amountPerTerm)
                        : '0',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'FCFA',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.green.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSelector(bool isDark) {
    final paymentMethods = [
      PaymentMethod(id: 2, label: 'ORANGE CI', image: 'images/orange.jpg'),
      PaymentMethod(id: 3, label: 'WAVE', image: 'images/wave.jpg'),
      PaymentMethod(id: 4, label: 'CASH', image: 'images/cash.png'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Mode de paiement",
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: paymentMethods.map((method) {
              final isSelected = _selectedPayment == method.label;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedPayment = method.label;
                    if (method.label == 'CASH') {
                      _contactController.text = 'CASH';
                    } else {
                      _contactController.clear();
                    }
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF6C63FF).withOpacity(0.1)
                        : (isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade100),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF6C63FF)
                          : (isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        method.image,
                        width: 30,
                        height: 30,
                        errorBuilder: (_, __, ___) => const Icon(Icons.payment, size: 30),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        method.label,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFF6C63FF)
                              : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: Color(0xFF6C63FF),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildContactField(bool isDark) {
    return TextFormField(
      controller: _contactController,
      enabled: _isPhoneFieldEnabled,
      keyboardType: TextInputType.phone,
      style: GoogleFonts.inter(
        color: isDark ? Colors.white : const Color(0xFF1E293B),
      ),
      decoration: InputDecoration(
        labelText: _isPhoneFieldEnabled ? 'Numéro de téléphone' : 'Mode Cash',
        hintText: _getPhoneHint(),
        hintStyle: GoogleFonts.inter(
          color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
        ),
        prefixIcon: _isPhoneFieldEnabled 
            ? const Icon(Icons.phone_rounded)
            : const Icon(Icons.money_rounded),
        prefixIconColor: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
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
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF6C63FF),
            width: 2,
          ),
        ),
        filled: !_isPhoneFieldEnabled,
        fillColor: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade50,
      ),
      validator: (value) {
        if (_isPhoneFieldEnabled) {
          if (value == null || value.isEmpty) {
            return 'Ce champ est obligatoire';
          }
          final prefix = _getPhonePrefix();
          if (prefix != null && !value.startsWith(prefix)) {
            return 'Le numéro doit commencer par $prefix';
          }
          if (value.length != 10) {
            return 'Le numéro doit contenir 10 chiffres';
          }
        }
        return null;
      },
      onChanged: (value) {
        if (value.length > 10) {
          _contactController.text = value.substring(0, 10);
          _contactController.selection = TextSelection.collapsed(offset: 10);
        }
      },
    );
  }

  Widget _buildFilePickerButton(bool isDark) {
    return GestureDetector(
      onTap: _joindreFichier,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _selectedFile != null
                ? Colors.green.shade400
                : (isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200),
            width: _selectedFile != null ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              _selectedFile != null ? Icons.check_circle_rounded : Icons.attach_file_rounded,
              color: _selectedFile != null ? Colors.green.shade400 : const Color(0xFF6C63FF),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _selectedFile != null
                    ? 'Fichier sélectionné'
                    : 'Joindre votre relevé de solde',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: _selectedFile != null ? FontWeight.w600 : FontWeight.w500,
                  color: _selectedFile != null
                      ? Colors.green.shade600
                      : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                ),
              ),
            ),
            if (_selectedFile != null)
              Icon(
                Icons.file_present_rounded,
                color: Colors.green.shade400,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton(bool isDark) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitLoan,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C63FF),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                "Soumettre la demande",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
      ),
    );
  }
}

// ============================================================
// PAYMENT METHOD MODEL
// ============================================================
class PaymentMethod {
  final int id;
  final String label;
  final String image;

  const PaymentMethod({
    required this.id,
    required this.label,
    required this.image,
  });
}
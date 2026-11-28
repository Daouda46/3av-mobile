import 'dart:io';

import 'package:catalogue_3av/widgets/finance/firstEmprunt.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../controllers/finance_controller.dart';
import '../widgets/finance/globalSummary.dart';
import '../widgets/finance/loanRepayement.dart';
import '../widgets/ui/ui.dart';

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
      backgroundColor: AppColors.background,
      floatingActionButton: Padding(
        padding: EdgeInsets.zero,
        child: FloatingActionButton.extended(
          onPressed: _showLoanFormModal,
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          icon: const Icon(Icons.add_rounded),
          label: Text('Nouvelle demande', style: AppTheme.font(size: 14, weight: FontWeight.w700, color: Colors.white)),
        ),
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverPersistentHeader(pinned: true, delegate: _FinanceTabsDelegate(_buildTabs())),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildLoansTab(isDark),
            _buildRepaymentsTab(isDark),
            _buildStatsTab(isDark),
          ],
        ),
      ),
    );
  }

  // ===== EN-TÊTE + SYNTHÈSE =====
  Widget _buildHeader() {
    final fmt = NumberFormat('#,##0', 'fr_FR');
    return Obx(() {
      final prets = _financeController.listePret;
      final total = prets.fold<int>(0, (s, p) => s + p.montantTotal);
      final rembourse = _financeController.remboursements
          .fold<double>(0, (s, r) => s + (r.montantRembourse ?? 0));
      final progress = total == 0 ? 0.0 : (rembourse / total).clamp(0.0, 1.0);

      return GradientHeader(
        eyebrow: 'Mon espace financier',
        title: 'Mes Finances',
        subtitle: '${prets.length} prêt${prets.length > 1 ? 's' : ''} enregistré${prets.length > 1 ? 's' : ''}',
        actions: [
          HeaderIconButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Actualiser',
            onTap: () {
              _financeController.getListePret();
              _financeController.getListeRemboursement();
            },
          ),
        ],
        bottom: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total à rembourser', style: AppTheme.font(size: 13, color: Colors.white.withOpacity(0.75))),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        fmt.format(total),
                        style: AppTheme.font(size: 30, weight: FontWeight.w800, color: Colors.white, letterSpacing: -1),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text('FCFA', style: AppTheme.font(size: 13, weight: FontWeight.w700, color: AppColors.accent)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => LinearProgressIndicator(
                    value: v,
                    minHeight: 8,
                    backgroundColor: Colors.white.withOpacity(0.18),
                    valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Remboursé : ${fmt.format(rembourse)} FCFA',
                      style: AppTheme.font(size: 12, weight: FontWeight.w600, color: Colors.white.withOpacity(0.85)),
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()} %',
                    style: AppTheme.font(size: 12, weight: FontWeight.w800, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildTabs() {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.body,
          labelStyle: AppTheme.font(size: 13, weight: FontWeight.w700),
          unselectedLabelStyle: AppTheme.font(size: 13, weight: FontWeight.w600),
          splashBorderRadius: BorderRadius.circular(12),
          tabs: const [
            Tab(height: 40, text: 'Mes prêts'),
            Tab(height: 40, text: 'Paiements'),
            Tab(height: 40, text: 'Synthèse'),
          ],
        ),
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
        color: AppColors.primary,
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
    return ListView(
      padding: const EdgeInsets.only(bottom: 90),
      children: [
        EmptyState(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Aucun prêt pour le moment',
          message: 'Besoin d\'un coup de pouce ? Faites votre demande en quelques secondes.',
          actionLabel: 'Nouvelle demande',
          actionIcon: Icons.add_rounded,
          onAction: _showLoanFormModal,
        ),
      ],
    );
  }

  Widget _buildEmptyRepaymentsState(bool isDark) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 90),
      children: const [
        EmptyState(
          icon: Icons.receipt_long_rounded,
          title: 'Aucun remboursement',
          message: 'Vos paiements apparaîtront ici dès le premier remboursement.',
          color: AppColors.success,
        ),
      ],
    );
  }

  Widget _buildEmptyStatsState(bool isDark) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 90),
      children: const [
        EmptyState(
          icon: Icons.insights_rounded,
          title: 'Pas encore de statistiques',
          message: 'La synthèse de vos remboursements sera disponible ici.',
          color: AppColors.accent,
        ),
      ],
    );
  }

  Widget _buildShimmerLoading() => const SkeletonList(count: 3, itemHeight: 96);

  // ===== SHOW LOAN FORM =====
  void _showLoanFormModal() {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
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
      AppFeedback.error('Impossible de sélectionner le fichier');
    }
  }

  Future<void> _submitLoan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedFile == null) {
      AppFeedback.error('Veuillez joindre votre relevé de solde');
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
        AppFeedback.success('Votre demande de prêt a bien été envoyée.');
      } else {
        AppFeedback.error("Échec de l'enregistrement de la demande.");
      }
    } catch (e) {
      AppFeedback.error('Erreur : ${e.toString()}');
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
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.attach_money_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Nouvelle demande de prêt",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppColors.ink,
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
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.fill,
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
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    NumberFormat('#,##0').format(_maxLoanAmount),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.ink,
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
                style: GoogleFonts.plusJakartaSans(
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
      style: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : AppColors.ink,
      ),
      decoration: InputDecoration(
        labelText: 'Montant à emprunter (FCFA)',
        labelStyle: GoogleFonts.plusJakartaSans(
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
            color: AppColors.primary,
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
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.fill,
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
              color: AppColors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Taux d'intérêt (7%)",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    _calculatedInterest > 0
                        ? NumberFormat('#,##0').format(_calculatedInterest)
                        : '0',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'FCFA',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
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
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : AppColors.ink,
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
                        ? AppColors.primary
                        : (isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade100),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$value',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                        ),
                      ),
                      Text(
                        'Trimestre${value > 1 ? 's' : ''}',
                        style: GoogleFonts.plusJakartaSans(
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
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.fill,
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
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    _amountPerTerm > 0
                        ? NumberFormat('#,##0').format(_amountPerTerm)
                        : '0',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.ink,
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
                style: GoogleFonts.plusJakartaSans(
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
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : AppColors.ink,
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
                        ? AppColors.primary.withOpacity(0.1)
                        : (isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade100),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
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
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? AppColors.primary
                              : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: AppColors.primary,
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
      style: GoogleFonts.plusJakartaSans(
        color: isDark ? Colors.white : AppColors.ink,
      ),
      decoration: InputDecoration(
        labelText: _isPhoneFieldEnabled ? 'Numéro de téléphone' : 'Mode Cash',
        hintText: _getPhoneHint(),
        hintStyle: GoogleFonts.plusJakartaSans(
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
            color: AppColors.primary,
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
          color: isDark ? const Color(0xFF2A2A2A) : AppColors.fill,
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
              color: _selectedFile != null ? Colors.green.shade400 : AppColors.primary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _selectedFile != null
                    ? 'Fichier sélectionné'
                    : 'Joindre votre relevé de solde',
                style: GoogleFonts.plusJakartaSans(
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
    return PrimaryButton(
      label: 'Soumettre la demande',
      icon: Icons.send_rounded,
      loading: _isSubmitting,
      onPressed: _submitLoan,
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
class _FinanceTabsDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _FinanceTabsDelegate(this.child);

  @override
  double get minExtent => 72;
  @override
  double get maxExtent => 72;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => SizedBox.expand(child: child);

  @override
  bool shouldRebuild(covariant _FinanceTabsDelegate oldDelegate) => true;
}

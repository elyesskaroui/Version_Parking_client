import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RechargeWallet extends StatefulWidget {
  final double currentBalance;
  final Function(double) onRecharge;

  const RechargeWallet({
    Key? key,
    required this.currentBalance,
    required this.onRecharge,
  }) : super(key: key);

  @override
  State<RechargeWallet> createState() => _RechargeWalletState();
}

class _RechargeWalletState extends State<RechargeWallet> with SingleTickerProviderStateMixin {
  // 🎨 Couleurs - TOUT EN #FF9800
  static const Color primaryOrange = Color(0xFFFF9800);
  static const Color secondaryOrange = Color(0xFFFF9800); // Unifié
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkText = Color(0xFF212121);
  static const Color greyText = Color(0xFF757575);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color lightGrey = Color(0xFFF5F5F5);

  double _selectedAmount = 10.0;
  bool _isProcessing = false;
  String _selectedPaymentMethod = 'card'; // 'card', 'mobile', 'cash'
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Options de montants prédéfinis
  final List<double> _quickAmounts = [5.0, 10.0, 20.0, 50.0, 100.0, 200.0];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _processRecharge() async {
    setState(() => _isProcessing = true);
    HapticFeedback.mediumImpact();

    // Simuler le traitement du paiement
    await Future.delayed(const Duration(seconds: 2));

    setState(() => _isProcessing = false);

    if (mounted) {
      // Retourner le montant rechargé
      widget.onRecharge(_selectedAmount);
      
      // Afficher confirmation et retourner
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: white),
              const SizedBox(width: 12),
              Text('✨ ${_selectedAmount.toStringAsFixed(1)} DT ajoutés avec succès !'),
            ],
          ),
          backgroundColor: successGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.all(20),
        ),
      );

      // Retourner à la page précédente
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGrey,
      body: SafeArea(
        child: Column(
          children: [
            // AppBar personnalisée ultra-premium
            _buildPremiumAppBar(),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCurrentBalanceCard(),
                    const SizedBox(height: 24),
                    _buildQuickAmountsSection(),
                    const SizedBox(height: 24),
                    _buildPaymentMethodSection(),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
            
            _buildRechargeButton(),
          ],
        ),
      ),
    );
  }

  // 🎨 AppBar Premium
  Widget _buildPremiumAppBar() {
    return Container(
      decoration: BoxDecoration(
        color: white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: lightGrey,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
                child: const Icon(Icons.arrow_back_rounded, color: darkText, size: 24),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recharger',
                    style: TextStyle(
                      color: darkText,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    'Votre Portefeuille',
                    style: TextStyle(
                      color: greyText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [successGreen, Color(0xFF66BB6A)],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: successGreen.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.account_balance_wallet_rounded, color: white, size: 24),
            ),
          ],
        ),
      ),
    );
  }

  // 💰 Carte du solde actuel - ULTRA PREMIUM
  Widget _buildCurrentBalanceCard() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: successGreen.withOpacity(0.3),
                  blurRadius: 35,
                  offset: const Offset(0, 18),
                  spreadRadius: -5,
                ),
                BoxShadow(
                  color: successGreen.withOpacity(0.15),
                  blurRadius: 55,
                  offset: const Offset(0, 28),
                  spreadRadius: -12,
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment(-1.5, -1.5),
                  end: Alignment(1.5, 1.5),
                  colors: [
                    Color(0xFF4CAF50),
                    Color(0xFF66BB6A),
                    Color(0xFF81C784),
                    Color(0xFF66BB6A),
                    Color(0xFF4CAF50),
                  ],
                  stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                ),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: white.withOpacity(0.28),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'SOLDE ACTUEL',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: white.withOpacity(0.95),
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        widget.currentBalance.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w900,
                          color: white,
                          height: 0.9,
                          letterSpacing: -3,
                          shadows: [
                            Shadow(
                              color: Color(0x50000000),
                              offset: Offset(0, 6),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: Text(
                          'DT',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.info_outline_rounded, color: white, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Rechargez pour continuer vos achats',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: white.withOpacity(0.95),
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
      },
    );
  }

  // 💵 Section des montants rapides - ULTRA PREMIUM
  Widget _buildQuickAmountsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryOrange.withOpacity(0.2), secondaryOrange.withOpacity(0.15)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.bolt_rounded, color: primaryOrange, size: 24),
            ),
            const SizedBox(width: 14),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Montants rapides',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: darkText,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  'Sélectionnez un montant',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: greyText,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.4,
          ),
          itemCount: _quickAmounts.length,
          itemBuilder: (context, index) {
            final amount = _quickAmounts[index];
            final isSelected = amount == _selectedAmount;
            
            return GestureDetector(
              onTap: () {
                setState(() => _selectedAmount = amount);
                HapticFeedback.lightImpact();
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          begin: Alignment(-1.0, -1.0),
                          end: Alignment(1.0, 1.0),
                          colors: [
                            primaryOrange,
                            Color(0xFFFFA726),
                            secondaryOrange,
                          ],
                          stops: [0.0, 0.5, 1.0],
                        )
                      : null,
                  color: isSelected ? null : white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : Colors.grey.shade300,
                    width: 2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: primaryOrange.withOpacity(0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${amount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: isSelected ? white : primaryOrange,
                        height: 1,
                        shadows: isSelected ? const [
                          Shadow(
                            color: Color(0x40000000),
                            offset: Offset(0, 2),
                            blurRadius: 4,
                          ),
                        ] : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'DT',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: isSelected ? white.withOpacity(0.9) : greyText,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // 💳 Section méthodes de paiement - ULTRA PREMIUM
  Widget _buildPaymentMethodSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.payment_rounded, color: Color(0xFF2196F3), size: 24),
            ),
            const SizedBox(width: 14),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Méthode de paiement',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: darkText,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  'Choisissez votre mode',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: greyText,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildPaymentOption(
          id: 'card',
          icon: Icons.credit_card_rounded,
          title: 'Carte Bancaire',
          subtitle: 'Visa, Mastercard',
          color: const Color(0xFF2196F3),
        ),
        const SizedBox(height: 14),
        _buildPaymentOption(
          id: 'mobile',
          icon: Icons.phone_android_rounded,
          title: 'Mobile Money',
          subtitle: 'D17, Sobflous,Flouci',
          color: const Color(0xFF9C27B0),
        ),
        const SizedBox(height: 14),
        _buildPaymentOption(
          id: 'cash',
          icon: Icons.attach_money_rounded,
          title: 'Cash',
          subtitle: 'Paiement en espèces',
          color: const Color(0xFF4CAF50),
        ),
      ],
    );
  }

  Widget _buildPaymentOption({
    required String id,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    final isSelected = _selectedPaymentMethod == id;
    
    return GestureDetector(
      onTap: () {
        setState(() => _selectedPaymentMethod = id);
        HapticFeedback.lightImpact();
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2.5 : 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: darkText,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: greyText,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? color : Colors.grey.shade400,
                  width: 2.5,
                ),
                color: isSelected ? color : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: white, size: 18)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  // 🚀 Bouton de recharge - ULTRA PREMIUM
  Widget _buildRechargeButton() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: _isProcessing ? null : _processRecharge,
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment(-1.2, -1.2),
              end: Alignment(1.2, 1.2),
              colors: [
                successGreen,
                Color(0xFF66BB6A),
                Color(0xFF81C784),
                Color(0xFF66BB6A),
              ],
              stops: [0.0, 0.35, 0.65, 1.0],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: successGreen.withOpacity(0.5),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
              BoxShadow(
                color: successGreen.withOpacity(0.3),
                blurRadius: 45,
                offset: const Offset(0, 8),
                spreadRadius: -8,
              ),
            ],
          ),
          child: _isProcessing
              ? const Center(
                  child: SizedBox(
                    width: 30,
                    height: 30,
                    child: CircularProgressIndicator(
                      color: white,
                      strokeWidth: 3.5,
                    ),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.add_card_rounded,
                      color: white,
                      size: 32,
                      shadows: [
                        Shadow(
                          color: Color(0x40000000),
                          offset: Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    const Text(
                      'Recharger',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: white,
                        letterSpacing: 0.5,
                        shadows: [
                          Shadow(
                            color: Color(0x40000000),
                            offset: Offset(0, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: white.withOpacity(0.4),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '${_selectedAmount.toStringAsFixed(1)} DT',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'RechargeWallet.dart';

class Tichket extends StatefulWidget {
  final String ticketId;
  final String parkingZone;
  final String vehicleNumber;
  final DateTime startTime;
  final int durationMinutes;

  const Tichket({
    Key? key,
    required this.ticketId,
    required this.parkingZone,
    required this.vehicleNumber,
    required this.startTime,
    required this.durationMinutes,
  }) : super(key: key);

  @override
  State<Tichket> createState() => _TichketState();
}

class _TichketState extends State<Tichket> with TickerProviderStateMixin {
  // 🎨 Couleurs Orange Excellentes - TOUT EN #FF9800
  static const Color primaryOrange = Color(0xFFFF9800);
  static const Color secondaryOrange = Color(0xFFFF9800); // Unifié
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkText = Color(0xFF212121);
  static const Color greyText = Color(0xFF757575);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color cardShadow = Color(0x1A000000);
  
  // Prix fixe : 1 Dinar par ticket
  static const double ticketPrice = 1.0;
  
  int _ticketQuantity = 1;
  bool _isProcessing = false;
  double _walletBalance = 25.0; // Solde du portefeuille
  bool _showHistory = false; // Afficher/masquer l'historique
  bool _showConfetti = false; // Animation confettis
  
  // Historique des achats (simulé)
  final List<Map<String, dynamic>> _purchaseHistory = [
    {'quantity': 2, 'price': 2.0, 'date': '05 Nov 2025, 14:30'},
    {'quantity': 1, 'price': 1.0, 'date': '04 Nov 2025, 10:15'},
    {'quantity': 3, 'price': 3.0, 'date': '03 Nov 2025, 16:45'},
  ];
  
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late AnimationController _flashController;
  late Animation<double> _flashAnimation;
  
  @override
  void initState() {
    super.initState();
    
    // Animation d'entrée
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    // Animation de clignotement (flash/blink)
    _flashController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _flashAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _flashController, curve: Curves.easeInOut),
    );
    
    // Démarrer les animations
    _animationController.forward();
    _flashController.repeat(reverse: true);
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    _flashController.dispose();
    super.dispose();
  }
  
  double get _totalPrice => _ticketQuantity * ticketPrice;
  
  void _incrementQuantity() {
    if (_ticketQuantity < 10) {
      setState(() => _ticketQuantity++);
      HapticFeedback.lightImpact();
    }
  }
  
  void _decrementQuantity() {
    if (_ticketQuantity > 1) {
      setState(() => _ticketQuantity--);
      HapticFeedback.lightImpact();
    }
  }
  
  Future<void> _purchaseTicket() async {
    // Vérifier le solde
    if (_walletBalance < _totalPrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: white),
              const SizedBox(width: 12),
              const Text('Solde insuffisant ! Veuillez recharger votre portefeuille.'),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }
    
    setState(() => _isProcessing = true);
    HapticFeedback.mediumImpact();
    
    // Simuler le traitement du paiement
    await Future.delayed(const Duration(seconds: 2));
    
    setState(() {
      _isProcessing = false;
      _walletBalance -= _totalPrice; // Déduire du solde
      _showConfetti = true; // Afficher confettis
      
      // Ajouter à l'historique
      _purchaseHistory.insert(0, {
        'quantity': _ticketQuantity,
        'price': _totalPrice,
        'date': 'Maintenant',
      });
    });
    
    // Masquer confettis après 3 secondes
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _showConfetti = false);
      }
    });
    
    if (mounted) {
      // Afficher confirmation avec animation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: white),
              const SizedBox(width: 12),
              Text('$_ticketQuantity Ticket${_ticketQuantity > 1 ? 's' : ''} acheté${_ticketQuantity > 1 ? 's' : ''} avec succès!'),
            ],
          ),
          backgroundColor: successGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGrey,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildModernAppBar(),
                Expanded(
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          _buildWalletCard(), // 💰 Solde du portefeuille
                          const SizedBox(height: 16),
                          _buildHeroTicketCard(),
                          const SizedBox(height: 16),
                          _buildPromoBadge(), // 🎁 Badge promotionnel
                          const SizedBox(height: 24),
                          _buildQuantityCard(),
                          const SizedBox(height: 20),
                          _buildTotalCard(),
                          const SizedBox(height: 20),
                          _buildHistorySection(), // ⏱️ Historique
                        ],
                      ),
                    ),
                  ),
                ),
                _buildPurchaseButton(),
              ],
            ),
          ),
          // 🌟 Animation confettis
          if (_showConfetti) _buildConfettiAnimation(),
        ],
      ),
    );
  }
  
  // 💰 Carte du portefeuille
  Widget _buildWalletCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4CAF50).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.account_balance_wallet, color: white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Solde disponible',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_walletBalance.toStringAsFixed(1)} DT',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: white,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () async {
              HapticFeedback.lightImpact();
              // Navigation vers la page de recharge
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RechargeWallet(
                    currentBalance: _walletBalance,
                    onRecharge: (amount) {
                      setState(() => _walletBalance += amount);
                    },
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.add, color: Color(0xFF4CAF50), size: 18),
                  SizedBox(width: 4),
                  Text(
                    'Recharger',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF4CAF50),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // 🎁 Badge promotionnel
  Widget _buildPromoBadge() {
    return AnimatedBuilder(
      animation: _flashAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.98 + (_flashAnimation.value * 0.04),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF6B6B).withOpacity(0.9),
                  const Color(0xFFFF8E53).withOpacity(0.9),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF6B6B).withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.card_giftcard,
                  color: white.withOpacity(0.9 + (_flashAnimation.value * 0.1)),
                  size: 22,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    '🎉 Achetez 5, obtenez 1 GRATUIT !',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: white.withOpacity(0.9 + (_flashAnimation.value * 0.1)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  // ⏱️ Section historique
  Widget _buildHistorySection() {
    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: cardShadow,
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              setState(() => _showHistory = !_showHistory);
              HapticFeedback.lightImpact();
            },
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryOrange.withOpacity(0.1),
                borderRadius: _showHistory 
                    ? const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      )
                    : BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: primaryOrange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.history, color: primaryOrange, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Historique des achats',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: darkText,
                      ),
                    ),
                  ),
                  Icon(
                    _showHistory ? Icons.expand_less : Icons.expand_more,
                    color: primaryOrange,
                    size: 28,
                  ),
                ],
              ),
            ),
          ),
          if (_showHistory)
            Column(
              children: _purchaseHistory.map((purchase) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: lightGrey, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: successGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.check_circle, color: successGreen, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${purchase['quantity']} ticket${purchase['quantity'] > 1 ? 's' : ''}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: darkText,
                              ),
                            ),
                            Text(
                              purchase['date'],
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: greyText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${purchase['price'].toStringAsFixed(1)} DT',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: primaryOrange,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
  
  // 🌟 Animation confettis
  Widget _buildConfettiAnimation() {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _flashAnimation,
          builder: (context, child) {
            return CustomPaint(
              painter: ConfettiPainter(_flashAnimation.value),
            );
          },
        ),
      ),
    );
  }
  
  // AppBar moderne
  Widget _buildModernAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: white,
        boxShadow: [
          BoxShadow(
            color: cardShadow,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: lightGrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back, color: darkText, size: 24),
            ),
          ),
          const Expanded(
            child: Center(
              child: Column(
                children: [
                  Text(
                    'Parking Ticket',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: darkText,
                    ),
                  ),
                  Text(
                    'Achat rapide',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: greyText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 40), // Balance avec le bouton retour
        ],
      ),
    );
  }
  
  // Carte Hero avec le prix principal et flash blanc
  Widget _buildHeroTicketCard() {
    return AnimatedBuilder(
      animation: _flashAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(primaryOrange, white, _flashAnimation.value * 0.15)!,
                Color.lerp(secondaryOrange, white, _flashAnimation.value * 0.15)!,
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: primaryOrange.withOpacity(0.4),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
              // Flash blanc supplémentaire
              BoxShadow(
                color: white.withOpacity(_flashAnimation.value * 0.2),
                blurRadius: 40,
                offset: const Offset(0, 0),
                spreadRadius: 5,
              ),
            ],
          ),
          child: child,
        );
      },
      child: Column(
        children: [
          // Badge "1 Ticket" avec animation flash et transparence
          AnimatedBuilder(
            animation: _flashAnimation,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: white.withOpacity(0.15 + (_flashAnimation.value * 0.15)),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: white.withOpacity(0.2 + (_flashAnimation.value * 0.3)),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.confirmation_number_rounded,
                      color: white.withOpacity(0.85 + (_flashAnimation.value * 0.15)),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '1 Ticket de Parking',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: white.withOpacity(0.85 + (_flashAnimation.value * 0.15)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          
          const SizedBox(height: 24),
          
          // Prix principal
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'DT',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                ticketPrice.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.w900,
                  color: white,
                  height: 1,
                  letterSpacing: -3,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Durée avec animation flash et transparence
          AnimatedBuilder(
            animation: _flashAnimation,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: white.withOpacity(0.12 + (_flashAnimation.value * 0.18)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.access_time,
                      color: white.withOpacity(0.85 + (_flashAnimation.value * 0.15)),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Valable 1 heure',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: white.withOpacity(0.85 + (_flashAnimation.value * 0.15)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
  
  // Carte de sélection de quantité
  Widget _buildQuantityCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: cardShadow,
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryOrange.withOpacity(0.15), secondaryOrange.withOpacity(0.1)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.shopping_basket, color: primaryOrange, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'Nombre de tickets',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: darkText,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Sélecteur de quantité moderne
          Row(
            children: [
              Expanded(
                child: _buildModernQuantityButton(
                  icon: Icons.remove,
                  onTap: _decrementQuantity,
                  enabled: _ticketQuantity > 1,
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Affichage quantité
              Expanded(
                flex: 2,
                child: Container(
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryOrange.withOpacity(0.1), secondaryOrange.withOpacity(0.05)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: primaryOrange.withOpacity(0.3), width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$_ticketQuantity',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: primaryOrange,
                          height: 1,
                        ),
                      ),
                      Text(
                        _ticketQuantity > 1 ? 'tickets' : 'ticket',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: greyText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: _buildModernQuantityButton(
                  icon: Icons.add,
                  onTap: _incrementQuantity,
                  enabled: _ticketQuantity < 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildModernQuantityButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool enabled,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          gradient: enabled
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryOrange, secondaryOrange],
                )
              : null,
          color: enabled ? null : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(18),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: primaryOrange.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          color: enabled ? white : Colors.grey.shade400,
          size: 30,
        ),
      ),
    );
  }
  
  // Carte du total
  Widget _buildTotalCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: cardShadow,
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.receipt_long, color: successGreen, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'Récapitulatif',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: darkText,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          _buildTotalRow('Prix unitaire', '${ticketPrice.toStringAsFixed(1)} DT'),
          const SizedBox(height: 12),
          _buildTotalRow('Quantité', 'x $_ticketQuantity'),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(thickness: 1.5),
          ),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total à payer',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: darkText,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryOrange.withOpacity(0.15), secondaryOrange.withOpacity(0.1)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_totalPrice.toStringAsFixed(1)} DT',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: primaryOrange,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildTotalRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: greyText,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: darkText,
          ),
        ),
      ],
    );
  }
  
  // Bouton d'achat principal
  Widget _buildPurchaseButton() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: white,
        boxShadow: [
          BoxShadow(
            color: cardShadow,
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: _isProcessing ? null : _purchaseTicket,
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryOrange, secondaryOrange],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: primaryOrange.withOpacity(0.5),
                  blurRadius: 25,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: _isProcessing
                ? const Center(
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        color: white,
                        strokeWidth: 3,
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, color: white, size: 26),
                      const SizedBox(width: 12),
                      const Text(
                        'Confirmer l\'achat',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${_totalPrice.toStringAsFixed(1)} DT',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: white,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// 🎨 Painter pour les confettis
class ConfettiPainter extends CustomPainter {
  final double animationValue;
  
  ConfettiPainter(this.animationValue);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    final colors = [
      const Color(0xFFFF9800),
      const Color(0xFFF39C12),
      const Color(0xFF4CAF50),
      const Color(0xFFFF6B6B),
      const Color(0xFF4FC3F7),
      const Color(0xFFFFEB3B),
    ];
    
    for (int i = 0; i < 30; i++) {
      final x = (size.width / 30) * i + (animationValue * 20);
      final y = (animationValue * size.height) + (i * 15);
      final color = colors[i % colors.length];
      
      paint.color = color.withOpacity(1.0 - animationValue);
      
      // Dessiner des confettis (cercles et rectangles)
      if (i % 2 == 0) {
        canvas.drawCircle(Offset(x, y), 6, paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(center: Offset(x, y), width: 8, height: 12),
          paint,
        );
      }
    }
  }
  
  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) => true;
}

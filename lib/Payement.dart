import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:openstreetmap/Credit%20card.dart';

class PaymentMethodScreen extends StatefulWidget {
  final double totalAmount;
  final Map<String, dynamic>? bookingData; // Ajouter ce paramètre

  const PaymentMethodScreen({
    Key? key,
    required this.totalAmount,
    this.bookingData, // Ajouter ce paramètre
  }) : super(key: key);

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}
class _PaymentMethodScreenState extends State<PaymentMethodScreen>
    with TickerProviderStateMixin {
  String selectedPaymentMethod = 'credit_card';
  bool isProcessing = false;
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late AnimationController _shimmerController;

  final List<PaymentMethodItem> paymentMethods = [
    PaymentMethodItem(
      id: 'credit_card',
      title: 'Credit Card',
      subtitle: 'Visa, Mastercard, AMEX',
      icon: Icons.credit_card,
      iconColor: Color(0xFF1565C0),
      iconBackgroundColor: Color(0xFFE3F2FD),
      isRecommended: true,
    ),
    PaymentMethodItem(
      id: 'banque_tunisie',
      title: 'Banque de Tunisie',
      subtitle: 'Direct bank transfer',
      icon: Icons.account_balance,
      iconColor: Color(0xFF2E7D32),
      iconBackgroundColor: Color(0xFFE8F5E8),
    ),
    PaymentMethodItem(
      id: 'paypal',
      title: 'PayPal',
      subtitle: 'Pay with your PayPal account',
      icon: Icons.payment,
      iconColor: Color(0xFF1976D2),
      iconBackgroundColor: Color(0xFFE3F2FD),
    ),
    PaymentMethodItem(
      id: 'google_pay',
      title: 'Google Pay',
      subtitle: 'Quick & secure payment',
      icon: Icons.smartphone,
      iconColor: Color(0xFF4285F4),
      iconBackgroundColor: Color(0xFFE8F0FE),
    ),
    PaymentMethodItem(
      id: 'apple_pay',
      title: 'Apple Pay',
      subtitle: 'Touch ID or Face ID',
      icon: Icons.phone_iphone,
      iconColor: Color(0xFF000000),
      iconBackgroundColor: Color(0xFFF5F5F5),
    ),
    PaymentMethodItem(
      id: 'use_wallet',
      title: 'Digital Wallet',
      subtitle: 'Use your app wallet balance',
      icon: Icons.account_balance_wallet,
      iconColor: Color(0xFFFF8F00),
      iconBackgroundColor: Color(0xFFFFF3E0),
      badge: 'Balance: \$45.20',
    ),
    PaymentMethodItem(
      id: 'pay_on_spot',
      title: 'Pay on Arrival',
      subtitle: 'Cash or card at the location',
      icon: Icons.location_on,
      iconColor: Color(0xFF388E3C),
      iconBackgroundColor: Color(0xFFE8F5E8),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    
    _slideController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeController,
        child: Column(
          children: [
            _buildBookingSummary(),
            Expanded(child: _buildPaymentMethods()),
            _buildBottomSection(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.black.withOpacity(0.1),
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: const Text(
        'Payment Method',
        style: TextStyle(
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: false,
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.security, color: Colors.green[600], size: 16),
              const SizedBox(width: 4),
              Text(
                'Secure',
                style: TextStyle(
                  color: Colors.green[600],
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBookingSummary() {
    final isTowingPayment = widget.bookingData?['type'] == 'towing';
    
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isTowingPayment 
                ? [Color.fromARGB(255, 241, 135, 60), Color(0xFFFF8C00)] // Orange pour remorquage
                : [Color(0xFFFFB800), Color(0xFFFF9500)], // Jaune pour parking
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: (isTowingPayment ? Color(0xFFFF6B00) : Color(0xFFFFB800)).withOpacity(0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.grey.withOpacity(0.1 + (_shimmerController.value * 0.2)),
                        Colors.transparent,
                      ],
                      stops: [0.3, 0.5, 0.7],
                      begin: Alignment(-1.0 + (_shimmerController.value * 2), -1.0),
                      end: Alignment(1.0 + (_shimmerController.value * 2), 1.0),
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          isTowingPayment ? Icons.local_shipping : Icons.local_parking, 
                          color: Colors.white, 
                          size: 16
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isTowingPayment ? 'Paiement Remorquage' : 'Booking Summary',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (isTowingPayment) ...[
                    // Affichage pour paiement de remorquage
                    _buildSummaryRow('Véhicule', '${widget.bookingData!['vehiclePlate']}'),
                    _buildSummaryRow('Modèle', '${widget.bookingData!['vehicleModel']}'),
                    _buildSummaryRow('Couleur', '${widget.bookingData!['vehicleColor']}'),
                    _buildSummaryRow('Motif', '${widget.bookingData!['towingReason']}'),
                    _buildSummaryRow('Dépôt', '${widget.bookingData!['storageLocation']}'),
                    _buildSummaryRow('Emplacement', '${widget.bookingData!['storageSlot']}'),
                  ] else if (widget.bookingData != null) ...[
                    // Affichage pour réservation parking
                    _buildSummaryRow('Duration', '${widget.bookingData!['duration']?.toStringAsFixed(1) ?? 'N/A'} hours'),
                    _buildSummaryRow('Date', _formatDate(widget.bookingData!['date'])),
                    _buildSummaryRow('Time', '${_formatTime(widget.bookingData!['startTime'])} - ${_formatTime(widget.bookingData!['endTime'])}'),
                    if (widget.bookingData!.containsKey('selectedSlot'))
                      _buildSummaryRow('Slot', widget.bookingData!['selectedSlot']),
                    if (widget.bookingData!.containsKey('selectedFloor'))
                      _buildSummaryRow('Floor', '${widget.bookingData!['selectedFloor']}'),
                  ],
                  const Divider(color: Colors.white24, thickness: 0.8, height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isTowingPayment ? 'Montant Total' : 'Total Amount',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        isTowingPayment 
                          ? '${widget.totalAmount.toStringAsFixed(2)} DT'
                          : '\$${widget.totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _slideController,
        curve: Curves.elasticOut,
      )),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: paymentMethods.length,
        itemBuilder: (context, index) {
          final method = paymentMethods[index];
          return _buildPaymentMethodCard(method, index);
        },
      ),
    );
  }

  Widget _buildPaymentMethodCard(PaymentMethodItem method, int index) {
    final isSelected = selectedPaymentMethod == method.id;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        elevation: isSelected ? 8 : 2,
        shadowColor: isSelected ? const Color(0xFFFFB800).withOpacity(0.3) : Colors.black.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _selectPaymentMethod(method.id),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              border: Border.all(
                color: isSelected ? const Color(0xFFFFB800) : Colors.grey.withOpacity(0.2),
                width: isSelected ? 2 : 1,
              ),
              gradient: isSelected ? LinearGradient(
                colors: [Colors.white, const Color(0xFFFFB800).withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ) : null,
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: method.iconBackgroundColor,
                        borderRadius: BorderRadius.circular(16),
                        border: isSelected ? Border.all(
                          color: const Color(0xFFFFB800).withOpacity(0.3),
                          width: 2,
                        ) : null,
                      ),
                      child: Icon(
                        method.icon,
                        color: method.iconColor,
                        size: 28,
                      ),
                    ),
                    if (method.isRecommended)
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Popular',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        method.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? const Color(0xFFFFB800) : Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        method.subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      if (method.badge != null) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            method.badge!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.green[700],
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? const Color(0xFFFFB800) : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? const Color(0xFFFFB800) : Colors.grey[300]!,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.security, color: Colors.green[600], size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your payment is secured with 256-bit SSL encryption',
                    style: TextStyle(
                      color: Colors.green[600],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: isProcessing ? null : _handlePayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFB800),
                foregroundColor: Colors.white,
                elevation: 8,
                shadowColor: const Color(0xFFFFB800).withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isProcessing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.lock, size: 18),
                        const SizedBox(width: 12),
                        Text(
                          'Pay \$${widget.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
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

  void _selectPaymentMethod(String methodId) {
    HapticFeedback.selectionClick();
    setState(() {
      selectedPaymentMethod = methodId;
    });
  }

  // ✅ MÉTHODE MISE À JOUR AVEC NAVIGATION VERS CREDIT CARD
  void _handlePayment() {
    final selectedMethod = paymentMethods.firstWhere(
      (method) => method.id == selectedPaymentMethod,
    );
    
    HapticFeedback.mediumImpact();
    
    // Si credit card est sélectionné, naviguer vers CreditCardScreen
    if (selectedPaymentMethod == 'credit_card') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CreditCardScreen(
            totalAmount: widget.totalAmount,
            bookingData: widget.bookingData,
          ),
        ),
      );
    } else {
      // Pour les autres méthodes de paiement, afficher la modal de confirmation
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => _buildPaymentConfirmationSheet(selectedMethod),
      );
    }
  }

  Widget _buildPaymentConfirmationSheet(PaymentMethodItem selectedMethod) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 20),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.payment,
                    size: 64,
                    color: Color(0xFFFFB800),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Confirm Payment',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildConfirmationDetails(selectedMethod),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: const BorderSide(color: Color(0xFFFFB800)),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              color: Color(0xFFFFB800),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _processAlternativePayment();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFB800),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Confirm Payment',
                            style: TextStyle(
                              color: Colors.white,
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
        ],
      ),
    );
  }

  Widget _buildConfirmationDetails(PaymentMethodItem selectedMethod) {
    final isTowingPayment = widget.bookingData?['type'] == 'towing';
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: selectedMethod.iconBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  selectedMethod.icon,
                  color: selectedMethod.iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedMethod.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      selectedMethod.subtitle,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildConfirmationRow(
            isTowingPayment ? 'Montant' : 'Amount', 
            isTowingPayment 
              ? '${widget.totalAmount.toStringAsFixed(2)} DT'
              : '\$${widget.totalAmount.toStringAsFixed(2)}'
          ),
          if (widget.bookingData != null) ...[
            if (isTowingPayment) ...[
              // Informations de remorquage
              _buildConfirmationRow('Véhicule', widget.bookingData!['vehiclePlate']),
              _buildConfirmationRow('Modèle', widget.bookingData!['vehicleModel']),
              _buildConfirmationRow('Dépôt', widget.bookingData!['storageLocation']),
              _buildConfirmationRow('Emplacement', widget.bookingData!['storageSlot']),
            ] else ...[
              // Informations de parking
              _buildConfirmationRow('Duration', '${widget.bookingData!['duration']?.toStringAsFixed(1) ?? 'N/A'} hours'),
              _buildConfirmationRow('Date', _formatDate(widget.bookingData!['date'])),
              if (widget.bookingData!.containsKey('selectedSlot'))
                _buildConfirmationRow('Slot', widget.bookingData!['selectedSlot']),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildConfirmationRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ MÉTHODE POUR LES AUTRES MOYENS DE PAIEMENT (NON CREDIT CARD)
  void _processAlternativePayment() {
    setState(() {
      isProcessing = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFB800)),
                strokeWidth: 3,
              ),
              const SizedBox(height: 24),
              const Text(
                'Processing Payment',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please wait while we process your payment securely...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pop(context); // Close processing dialog
        setState(() {
          isProcessing = false;
        });
        _showSuccessDialog();
      }
    });
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Payment Successful!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your parking spot has been reserved. You will receive a confirmation email shortly.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB800),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date is DateTime) {
      return '${date.day}/${date.month}/${date.year}';
    }
    return 'N/A';
  }

  String _formatTime(dynamic time) {
    if (time is TimeOfDay) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
    return 'N/A';
  }
}

class PaymentMethodItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;
  final bool isRecommended;
  final String? badge;

  PaymentMethodItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
    this.isRecommended = false,
    this.badge,
  });
}
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:openstreetmap/Booking%20confirmation.dart';

class CreditCardScreen extends StatefulWidget {
  final double totalAmount;
  final Map<String, dynamic>? bookingData;

  const CreditCardScreen({
    Key? key,
    required this.totalAmount,
    this.bookingData,
  }) : super(key: key);

  @override
  State<CreditCardScreen> createState() => _CreditCardScreenState();
}

class _CreditCardScreenState extends State<CreditCardScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _expiryDateController = TextEditingController();
  final _cvvController = TextEditingController();
  final _cardHolderController = TextEditingController();
  
  bool saveCard = false;
  bool isProcessing = false;
  late AnimationController _flipController;
  late AnimationController _fadeController;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  
  String cardType = 'visa'; // Default card type
  bool isCardValid = false;
  
  // Couleurs des cartes selon le type
  Map<String, List<Color>> cardColors = {
    'visa': [Color(0xFF1A237E), Color(0xFF3949AB)],
    'mastercard': [Color(0xFFEB001B), Color(0xFFFF5F00)],
    'amex': [Color(0xFF006FCF), Color(0xFF0099CC)],
    'default': [Color(0xFFFFB800), Color(0xFFFF9500)],
  };
  
  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _setupListeners();
  }

  void _initializeAnimations() {
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 800), // Animation plus fluide
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _shakeAnimation = Tween<double>(
      begin: 0.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticIn,
    ));
    
    _fadeController.forward();
  }

  void _setupListeners() {
    _cardNumberController.addListener(() {
      _detectCardType(_cardNumberController.text);
      _validateCard();
    });
    
    _expiryDateController.addListener(_validateCard);
    _cvvController.addListener(_validateCard);
    _cardHolderController.addListener(_validateCard);
  }

  @override
  void dispose() {
    _flipController.dispose();
    _fadeController.dispose();
    _shakeController.dispose();
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    _cardHolderController.dispose();
    super.dispose();
  }

  void _detectCardType(String cardNumber) {
    String type = 'default';
    if (cardNumber.startsWith('4')) {
      type = 'visa';
    } else if (cardNumber.startsWith('5') || cardNumber.startsWith('2')) {
      type = 'mastercard';
    } else if (cardNumber.startsWith('3')) {
      type = 'amex';
    }
    
    if (cardType != type) {
      setState(() {
        cardType = type;
      });
    }
  }

  void _validateCard() {
    bool valid = _cardNumberController.text.replaceAll(' ', '').length >= 16 &&
                 _expiryDateController.text.length >= 5 &&
                 _cvvController.text.length >= 3 &&
                 _cardHolderController.text.isNotEmpty;
    
    if (isCardValid != valid) {
      setState(() {
        isCardValid = valid;
      });
    }
  }

  void _flipCard() {
    HapticFeedback.lightImpact(); // Retour haptique
    if (_flipController.value < 0.5) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
  }

  void _shakeCard() {
    _shakeController.forward().then((_) {
      _shakeController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeController,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(), // Physics améliorées
          child: Column(
            children: [
              const SizedBox(height: 20),
              _buildCreditCard(),
              const SizedBox(height: 32),
              _buildCardForm(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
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
        'Credit card',
        style: TextStyle(
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: false,
      actions: [
        // Indicateur de validation
        Container(
          margin: const EdgeInsets.only(right: 16),
          child: Icon(
            isCardValid ? Icons.check_circle : Icons.circle_outlined,
            color: isCardValid ? Colors.green : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildCreditCard() {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            height: 200,
            child: GestureDetector(
              onTap: _flipCard,
              child: Hero( // Animation Hero pour les transitions
                tag: 'credit_card',
                child: AnimatedBuilder(
                  animation: _flipController,
                  builder: (context, child) {
                    final isFlipped = _flipController.value > 0.5;
                    return Transform(
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(_flipController.value * 3.14159),
                      alignment: Alignment.center,
                      child: isFlipped ? _buildCardBack() : _buildCardFront(),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCardFront() {
    List<Color> colors = cardColors[cardType] ?? cardColors['default']!;
    
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: colors[0].withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Pattern de fond animé
          ...List.generate(3, (index) => Positioned(
            right: -50 + (index * 30),
            bottom: -50 + (index * 25),
            child: TweenAnimationBuilder<double>(
              duration: Duration(milliseconds: 2000 + (index * 500)),
              tween: Tween(begin: 0.5, end: 1.0),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    width: 150 - (index * 35),
                    height: 150 - (index * 35),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1 - (index * 0.02)),
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
              onEnd: () {
                // Animation en boucle
                Future.delayed(Duration(milliseconds: 1000), () {
                  if (mounted) setState(() {});
                });
              },
            ),
          )),
          
          // Contenu de la carte
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Credit card',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    _buildCardTypeBadge(),
                  ],
                ),
                const SizedBox(height: 32),
                
                // Numéro de carte avec animation
                TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 300),
                  tween: Tween(begin: 0, end: 1),
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Text(
                        _formatCardNumber(_cardNumberController.text),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 2,
                          fontFamily: 'monospace',
                        ),
                      ),
                    );
                  },
                ),
                
                const Spacer(),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildExpirySection(),
                    Flexible(child: _buildCardHolderSection()),
                    _buildVisaLogo(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardTypeBadge() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        cardType.toUpperCase(),
        style: TextStyle(
          color: cardColors[cardType]?[0] ?? Colors.orange,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildExpirySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'VALID\nTHRU',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 8,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _expiryDateController.text.isEmpty ? 'MM/YY' : _expiryDateController.text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  Widget _buildCardHolderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _cardHolderController.text.isEmpty ? 'CARD HOLDER' : _cardHolderController.text.toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildVisaLogo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        cardType == 'mastercard' ? 'MC' : cardType.toUpperCase().substring(0, 4),
        style: TextStyle(
          color: cardColors[cardType]?[0] ?? Colors.orange,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildCardBack() {
    List<Color> colors = cardColors[cardType] ?? cardColors['default']!;
    
    return Transform(
      transform: Matrix4.identity()..rotateY(3.14159),
      alignment: Alignment.center,
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: colors[0].withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              height: 40,
              color: Colors.black,
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Center(
                        child: Text(
                          _cvvController.text.isEmpty ? 'XXX' : _cvvController.text,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'CVV',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardForm() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Enter your card details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                // Indicateur de sécurité
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.security, size: 16, color: Colors.green),
                    const SizedBox(width: 4),
                    Text(
                      'Secure',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            _buildCardNumberField(),
            const SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(child: _buildExpiryField()),
                const SizedBox(width: 16),
                Expanded(child: _buildCVVField()),
              ],
            ),
            
            const SizedBox(height: 20),
            _buildCardHolderField(),
            const SizedBox(height: 20),
            _buildSaveCardCheckbox(),
          ],
        ),
      ),
    );
  }

  Widget _buildCardNumberField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Card number',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _cardNumberController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(16),
            _CardNumberFormatter(),
          ],
          onTap: () {
            if (_flipController.value > 0.5) {
              _flipController.reverse();
            }
          },
          decoration: _buildInputDecoration(
            'Enter card number',
            suffixIcon: _getCardIcon(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter card number';
            }
            if (value.replaceAll(' ', '').length < 16) {
              return 'Please enter a valid card number';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget? _getCardIcon() {
    IconData? iconData;
    Color? color;
    
    switch (cardType) {
      case 'visa':
        iconData = Icons.credit_card;
        color = Colors.blue;
        break;
      case 'mastercard':
        iconData = Icons.credit_card;
        color = Colors.red;
        break;
      case 'amex':
        iconData = Icons.credit_card;
        color = Colors.cyan;
        break;
      default:
        return null;
    }
    
    return Icon(iconData, color: color, size: 24);
  }

  Widget _buildExpiryField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Expire date',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _expiryDateController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
            _ExpiryDateFormatter(),
          ],
          onTap: () {
            if (_flipController.value > 0.5) {
              _flipController.reverse();
            }
          },
          decoration: _buildInputDecoration('MM/YY'),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Required';
            }
            if (value.length < 5) {
              return 'Invalid';
            }
            // Validation de la date d'expiration
            List<String> parts = value.split('/');
            if (parts.length == 2) {
              int month = int.tryParse(parts[0]) ?? 0;
              if (month < 1 || month > 12) {
                return 'Invalid month';
              }
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCVVField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'CVV',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () => _showCVVInfo(),
              child: Icon(
                Icons.help_outline,
                size: 16,
                color: Colors.grey[400],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _cvvController,
          keyboardType: TextInputType.number,
          obscureText: true, // Masquer le CVV
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          onTap: () {
            _flipController.forward();
          },
          decoration: _buildInputDecoration('CVV'),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Required';
            }
            if (value.length < 3) {
              return 'Invalid';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCardHolderField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Name on card',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _cardHolderController,
          textCapitalization: TextCapitalization.words,
          onTap: () {
            if (_flipController.value > 0.5) {
              _flipController.reverse();
            }
          },
          decoration: _buildInputDecoration('Enter card holder name'),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter card holder name';
            }
            if (value.trim().split(' ').length < 2) {
              return 'Please enter full name';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSaveCardCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: saveCard,
          onChanged: (value) {
            setState(() {
              saveCard = value ?? false;
            });
            if (saveCard) {
              HapticFeedback.selectionClick();
            }
          },
          activeColor: cardColors[cardType]?[0] ?? const Color(0xFFFFB800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const Flexible(
          child: Text(
            'Save this card for future payments',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: cardColors[cardType]?[0] ?? const Color(0xFFFFB800), 
          width: 2
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }

  Widget _buildBottomButton() {
    Color buttonColor = isCardValid 
        ? (cardColors[cardType]?[0] ?? const Color(0xFFFFB800))
        : Colors.grey[400]!;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Résumé du montant
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '\$${widget.totalAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: buttonColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          SizedBox(
            width: double.infinity,
            height: 56,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              child: ElevatedButton(
                onPressed: isProcessing ? null : _handlePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  foregroundColor: Colors.white,
                  elevation: isCardValid ? 2 : 0,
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
                          const Icon(Icons.lock, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Secure Payment - \$${widget.totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCardNumber(String cardNumber) {
    if (cardNumber.isEmpty) return 'XXXX XXXX XXXX XXXX';
    
    String formatted = cardNumber.replaceAll(' ', '');
    String result = '';
    
    for (int i = 0; i < formatted.length; i++) {
      if (i > 0 && i % 4 == 0) {
        result += ' ';
      }
      result += formatted[i];
    }
    
    while (result.replaceAll(' ', '').length < 16) {
      if (result.replaceAll(' ', '').length > 0 && result.replaceAll(' ', '').length % 4 == 0) {
        result += ' ';
      }
      result += 'X';
    }
    
    return result;
  }

  void _handlePayment() {
    if (!isCardValid) {
      _shakeCard();
      return;
    }
    
    if (_formKey.currentState!.validate()) {
      setState(() {
        isProcessing = true;
      });
      
      HapticFeedback.mediumImpact();

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            isProcessing = false;
          });
          _showSuccessDialog();
        }
      });
    } else {
      _shakeCard();
    }
  }
  

  void _showCVVInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('What is CVV?'),
        content: const Text(
          'CVV (Card Verification Value) is a 3-digit security code on the back of your card. It helps verify that you have the physical card.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
void _showSuccessDialog() {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenHeight = MediaQuery.of(context).size.height;
          final dialogHeight = screenHeight * 0.7; // 70% de la hauteur de l'écran
          
          return Center(
            child: Container(
              width: constraints.maxWidth * 0.9,
              height: dialogHeight,
              margin: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Stack(
                  children: [
                    // Confetti animation background
                    ...List.generate(8, (index) => Positioned(
                      left: 30.0 + (index % 3) * 100.0,
                      top: 60.0 + (index ~/ 3) * 80.0,
                      child: TweenAnimationBuilder<double>(
                        duration: Duration(milliseconds: 1200 + (index * 80)),
                        tween: Tween(begin: 0, end: 1),
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(
                              (index.isEven ? -1 : 1) * 25 * value,
                              -80 * value + 40 * (value * value),
                            ),
                            child: Transform.rotate(
                              angle: value * 3.14159 * 2,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: [
                                    const Color(0xFFFFB800),
                                    const Color(0xFF4CAF50),
                                    const Color(0xFF2196F3),
                                    const Color(0xFFFF5722),
                                    const Color(0xFF9C27B0),
                                  ][index % 5],
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    )),
                    
                    Container(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Animated success icon
                          TweenAnimationBuilder<double>(
                            duration: const Duration(milliseconds: 800),
                            tween: Tween(begin: 0, end: 1),
                            builder: (context, value, child) {
                              return Transform.scale(
                                scale: value,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Pulse effect
                                    Container(
                                      width: 100 * value,
                                      height: 100 * value,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF4CAF50).withOpacity(0.1),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    Container(
                                      width: 80 * value,
                                      height: 80 * value,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF4CAF50).withOpacity(0.2),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    // Main success icon
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0xFF4CAF50),
                                            blurRadius: 15,
                                            offset: Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 30,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Success title
                          const Text(
                            'Payment Successful!',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                              letterSpacing: 0.5,
                            ),
                          ),
                          
                          const SizedBox(height: 12),
                          
                          // Success message
                          Text(
                            'Successful made payment for your parking',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                              height: 1.5,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Transaction ID
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF4CAF50).withOpacity(0.1),
                                  const Color(0xFF4CAF50).withOpacity(0.05),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFF4CAF50).withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.receipt_outlined,
                                  color: const Color(0xFF4CAF50),
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'ID: ${_generateTransactionId()}',
                                  style: TextStyle(
                                    color: const Color(0xFF4CAF50),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Buttons - Updated with BookingConfirmationScreen navigation
                          Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    // Navigation vers BookingConfirmationScreen
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => BookingConfirmationScreen(
                                          totalAmount: widget.totalAmount,
                                          bookingData: widget.bookingData ?? {},
                                          paymentMethod: 'Credit card',
                                          cardNumber: '**** **** **** ${_cardNumberController.text.replaceAll(' ', '').length >= 4 ? _cardNumberController.text.replaceAll(' ', '').substring(_cardNumberController.text.replaceAll(' ', '').length - 4) : '****'}',
                                        ),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFB800),
                                    foregroundColor: Colors.white,
                                    elevation: 6,
                                    shadowColor: const Color(0xFFFFB800).withOpacity(0.4),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.check_circle, size: 18),
                                      SizedBox(width: 8),
                                      Text(
                                        'Done',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              
                              const SizedBox(height: 12),
                              
                              SizedBox(
                                width: double.infinity,
                                height: 44,
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    _showReceiptDialog();
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.grey[600],
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.receipt_outlined, size: 16),
                                      SizedBox(width: 6),
                                      Text(
                                        'View Receipt',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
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
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

  void _showReceiptDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Text(
                    'Receipt',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 16),
              _buildReceiptRow('Card Number:', '**** **** **** ${_cardNumberController.text.replaceAll(' ', '').length >= 4 ? _cardNumberController.text.replaceAll(' ', '').substring(_cardNumberController.text.replaceAll(' ', '').length - 4) : '****'}'),
              _buildReceiptRow('Amount:', '\${widget.totalAmount.toStringAsFixed(2)}'),
              _buildReceiptRow('Date:', DateTime.now().toString().substring(0, 19)),
              _buildReceiptRow('Transaction ID:', _generateTransactionId()),
              _buildReceiptRow('Status:', 'Completed'),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Implement share receipt functionality
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Receipt shared!')),
                    );
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Share Receipt'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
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

  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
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

  String _generateTransactionId() {
    return 'TX${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
  }
}

// Card number formatter
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String text = newValue.text.replaceAll(' ', '');
    StringBuffer formatted = StringBuffer();
    
    for (int i = 0; i < text.length; i++) {
      if (i > 0 && i % 4 == 0) {
        formatted.write(' ');
      }
      formatted.write(text[i]);
    }
    
    return TextEditingValue(
      text: formatted.toString(),
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// Expiry date formatter with validation
class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String text = newValue.text.replaceAll('/', '');
    StringBuffer formatted = StringBuffer();
    
    for (int i = 0; i < text.length; i++) {
      if (i == 2) {
        formatted.write('/');
      }
      formatted.write(text[i]);
    }
    
    return TextEditingValue(
      text: formatted.toString(),
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
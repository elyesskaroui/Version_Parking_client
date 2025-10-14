import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:openstreetmap/ApiService_IA.dart';

class ParkingAiChatScreen extends StatefulWidget {
  final Map<int, Map<String, ParkingSlotInfo>>? parkingData;

  const ParkingAiChatScreen({Key? key, this.parkingData}) : super(key: key);

  @override
  _ParkingAiChatScreenState createState() => _ParkingAiChatScreenState();
}

class _ParkingAiChatScreenState extends State<ParkingAiChatScreen>
    with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  final GeminiApiService _geminiService = GeminiApiService();
  
  bool _isLoading = false;
  bool _isTyping = false;
  late Map<int, Map<String, ParkingSlotInfo>> _parkingData;

  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late AnimationController _statsController;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    
    _parkingData = widget.parkingData ?? _getUpdatedParkingData();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _statsController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
    
    _addProfessionalWelcomeMessage();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _pulseController.dispose();
    _fadeController.dispose();
    _statsController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }
Map<int, Map<String, ParkingSlotInfo>> _getUpdatedParkingData() {
    return {
      // 1er étage : 6/18 disponibles (4 normales: A2,A5,B3,B1 + 2 électriques: A8,B6)
      1: {
        'A0': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A1': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
        'A2': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'A3': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A4': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
        'A5': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'A6': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A7': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A8': ParkingSlotInfo(isOccupied: false, isElectric: true),   // Libre électrique
        'B0': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B1': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'B2': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
        'B3': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'B4': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B5': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B6': ParkingSlotInfo(isOccupied: false, isElectric: true),   // Libre électrique
        'B7': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B8': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
      },
      
      // 2ème étage : 7/18 disponibles (6 normales: A0,A3,A6,B2,B5,B7 + 1 électrique: B4)
      2: {
        'A0': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'A1': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A2': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
        'A3': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'A4': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A5': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
        'A6': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'A7': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A8': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B0': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B1': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B2': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'B3': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B4': ParkingSlotInfo(isOccupied: false, isElectric: true),   // Libre électrique
        'B5': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'B6': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
        'B7': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'B8': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
      },
      
      // 3ème étage : 7/18 disponibles (5 normales: A4,A7,B0,B6,B8 + 2 électriques: A1,B3)
      3: {
        'A0': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A1': ParkingSlotInfo(isOccupied: false, isElectric: true),   // Libre électrique
        'A2': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A3': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A4': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'A5': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
        'A6': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A7': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'A8': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B0': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'B1': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B2': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
        'B3': ParkingSlotInfo(isOccupied: false, isElectric: true),   // Libre électrique
        'B4': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B5': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B6': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'B7': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
        'B8': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
      },
      
      // 4ème étage : 8/18 disponibles (6 normales: A0,A5,A8,B1,B4,B7 + 2 électriques: A2,B0)
      4: {
        'A0': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'A1': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A2': ParkingSlotInfo(isOccupied: false, isElectric: true),   // Libre électrique
        'A3': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A4': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A5': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'A6': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
        'A7': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'A8': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'B0': ParkingSlotInfo(isOccupied: false, isElectric: true),   // Libre électrique
        'B1': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'B2': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B3': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
        'B4': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'B5': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B6': ParkingSlotInfo(isOccupied: true, isElectric: false),   // Occupée normale
        'B7': ParkingSlotInfo(isOccupied: false, isElectric: false),  // Libre normale
        'B8': ParkingSlotInfo(isOccupied: true, isElectric: true),    // Occupée électrique
      },
    };
  }
  Map<int, Map<String, dynamic>> _convertDataForAPI() {
    Map<int, Map<String, dynamic>> converted = {};
    
    _parkingData.forEach((floor, floorData) {
      converted[floor] = {};
      floorData.forEach((slotId, slotInfo) {
        converted[floor]![slotId] = {
          'isOccupied': slotInfo.isOccupied,
          'isElectric': slotInfo.isElectric,
        };
      });
    });
    
    return converted;
  }

  Map<String, dynamic> _getLocalStats() {
    int totalSlots = 0;
    int availableSlots = 0;
    int electricSlots = 0;
    Map<int, int> availableByFloor = {};

    for (int floor = 1; floor <= 4; floor++) {
      final floorData = _parkingData[floor]!;
      final available = floorData.values.where((slot) => !slot.isOccupied).length;
      final electric = floorData.values.where((slot) => !slot.isOccupied && slot.isElectric).length;
      
      totalSlots += floorData.length;
      availableSlots += available;
      electricSlots += electric;
      availableByFloor[floor] = available;
    }

    return {
      'totalSlots': totalSlots,
      'availableSlots': availableSlots,
      'electricSlots': electricSlots,
      'occupancyRate': ((totalSlots - availableSlots) / totalSlots * 100).round(),
      'availableByFloor': availableByFloor,
      'bestFloor': availableByFloor.entries.reduce((a, b) => a.value > b.value ? a : b).key,
    };
  }

  void _addProfessionalWelcomeMessage() {
    final stats = _getLocalStats();
    
    final welcomeText = """🎯 **ASSISTANT PARKING PROFESSIONNEL - SERVICE EXPERT**

📊 **SITUATION ACTUELLE EN TEMPS RÉEL :**
• **Disponibilité :** ${stats['availableSlots']}/${stats['totalSlots']} places (${100 - stats['occupancyRate']}% libre)
• **Stations électriques :** ${stats['electricSlots']} bornes de recharge disponibles
• **Recommandation principale :** ${stats['bestFloor']}${stats['bestFloor'] == 1 ? 'er' : 'ème'} étage optimal
• **Taux d'occupation :** ${stats['occupancyRate']}% (${stats['occupancyRate'] < 70 ? 'Fluide' : stats['occupancyRate'] < 85 ? 'Modéré' : 'Saturé'})

🚀 **SERVICES PROFESSIONNELS DISPONIBLES :**
• Analyse complète et recommandations stratégiques
• Localisation précise des places électriques
• Optimisation des temps de stationnement  
• Guidance d'accès et de proximité

💼 **Utilisez les boutons rapides pour un service instantané ou posez votre question spécifique.**

*Votre satisfaction et votre gain de temps sont notre priorité.*""";

    setState(() {
      _messages.add(ChatMessage(
        text: welcomeText,
        isUser: false,
        timestamp: DateTime.now(),
        messageType: MessageType.welcome,
      ));
    });
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _isLoading) return;

    final userMessage = _messageController.text.trim();
    _messageController.clear();

    setState(() {
      _messages.add(ChatMessage(
        text: userMessage,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isLoading = true;
      _isTyping = true;
    });

    _scrollToBottom();
    HapticFeedback.lightImpact();

    try {
      await Future.delayed(Duration(milliseconds: 1200));
      
      final response = await _geminiService.analyzeParkingData(
        userQuery: userMessage,
        parkingData: _convertDataForAPI(),
      );

      setState(() {
        _messages.add(ChatMessage(
          text: response,
          isUser: false,
          timestamp: DateTime.now(),
          messageType: MessageType.analysis,
        ));
        _isLoading = false;
        _isTyping = false;
      });

      _scrollToBottom();
      HapticFeedback.selectionClick();
      
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          text: "⚡ **ANALYSE LOCALE PROFESSIONNELLE**\n\n${_generateProfessionalLocalAnalysis(userMessage)}",
          isUser: false,
          timestamp: DateTime.now(),
          messageType: MessageType.error,
        ));
        _isLoading = false;
        _isTyping = false;
      });
      _scrollToBottom();
    }
  }

  String _generateProfessionalLocalAnalysis(String query) {
    final stats = _getLocalStats();
    final lowerQuery = query.toLowerCase();
    
    // LOGIQUE DE SALUTATION - Point principal
    if (lowerQuery.contains('bonjour') || 
        lowerQuery.contains('salut') || 
        lowerQuery.contains('hello') ||
        lowerQuery.contains('bonsoir') ||
        lowerQuery.contains('hi')) {
      return """👋 **SALUT !**

Je suis **Parking Expert I**, votre assistant parking virtuel. Je suis là pour vous aider à trouver la meilleure place de stationnement.

🎯 **JE PEUX VOUS AIDER AVEC :**
• Les places disponibles en temps réel
• La localisation des bornes électriques
• Les meilleurs emplacements selon vos besoins
• Les recommandations d'étages optimaux
• Les temps d'accès et de proximité

📊 **SITUATION ACTUELLE :**
• ${stats['availableSlots']} places disponibles sur ${stats['totalSlots']}
• ${stats['electricSlots']} bornes de recharge libres
• Meilleur étage : ${stats['bestFloor']}${stats['bestFloor'] == 1 ? 'er' : 'ème'}

N'hésitez pas à me poser vos questions sur les places disponibles, les bornes électriques ou les meilleurs emplacements ! 🚗⚡""";
    } 
    else if (lowerQuery.contains('électrique') || lowerQuery.contains('recharge')) {
      return _generateLocalElectricAnalysis();
    } 
    else if (lowerQuery.contains('analyse') || lowerQuery.contains('complet')) {
      return _generateLocalFullAnalysis();
    } 
    else if (lowerQuery.contains('meilleur') || lowerQuery.contains('étage')) {
      return _generateLocalFloorAnalysis();
    } 
    else {
      return """📊 **ANALYSE RAPIDE**

**Situation actuelle :** ${stats['availableSlots']} places disponibles
**Recommandation :** ${stats['bestFloor']}${stats['bestFloor'] == 1 ? 'er' : 'ème'} étage
**Places électriques :** ${stats['electricSlots']} bornes libres

*Service complet disponible avec connexion optimisée*""";
    }
  }

  String _generateLocalElectricAnalysis() {
    return """⚡ **PLACES ÉLECTRIQUES - LOCALISATION PRÉCISE**

**1er étage :** 2 places disponibles
• Place A8 - Proche ascenseur, accès facile
• Place B6 - Position stratégique, sortie rapide

**2ème étage :** 1 place disponible  
• Place B1 - Borne rapide 22kW, vue dégagée

**3ème étage :** 2 places disponibles
• Place A1 - Position premium, proche accès
• Place B2 - Borne récente, charge optimisée

**4ème étage :** 2 places disponibles
• Place A2 - Vue panoramique, toujours libre
• Place B8 - Position tranquille, charge sécurisée

**🎯 RECOMMANDATION :** 1er étage, place A8 pour l'accès optimal.""";
  }

  String _generateLocalFullAnalysis() {
    final stats = _getLocalStats();
    return """📊 **ANALYSE COMPLÈTE PROFESSIONNELLE**

**STATISTIQUES GLOBALES :**
• Capacité totale : ${stats['totalSlots']} places
• Disponibilité : ${stats['availableSlots']} places (${100 - stats['occupancyRate']}%)
• Places électriques : ${stats['electricSlots']} bornes actives
• Taux d'occupation : ${stats['occupancyRate']}%

**RÉPARTITION PAR ÉTAGE :**
• 1er étage : ${stats['availableByFloor'][1]} places (accès direct)
• 2ème étage : ${stats['availableByFloor'][2]} places (accès rapide) 
• 3ème étage : ${stats['availableByFloor'][3]} places (vue dégagée)
• 4ème étage : ${stats['availableByFloor'][4]} places (toujours disponible)

**RECOMMANDATION STRATÉGIQUE :**
Dirigez-vous vers le ${stats['bestFloor']}${stats['bestFloor'] == 1 ? 'er' : 'ème'} étage pour les meilleures options.""";
  }

  String _generateLocalFloorAnalysis() {
    final stats = _getLocalStats();
    return """🏢 **ANALYSE COMPARATIVE DES ÉTAGES**

**ÉTAGE RECOMMANDÉ : ${stats['bestFloor']}${stats['bestFloor'] == 1 ? 'er' : 'ème'}**
• ${stats['availableByFloor'][stats['bestFloor']]} places disponibles
• Avantages : ${_getFloorAdvantages(stats['bestFloor'])}
• Temps d'accès : ${stats['bestFloor']} minute(s)

**COMPARAISON COMPLÈTE :**
• 1er étage : ${stats['availableByFloor'][1]} places - Accès immédiat
• 2ème étage : ${stats['availableByFloor'][2]} places - Bon compromis
• 3ème étage : ${stats['availableByFloor'][3]} places - Vue panoramique
• 4ème étage : ${stats['availableByFloor'][4]} places - Maximum de choix""";
  }

  String _getFloorAdvantages(int floor) {
    switch (floor) {
      case 1: return "Accès direct, proximité entrée";
      case 2: return "Équilibre optimal accès/choix";
      case 3: return "Vue dégagée, calme";
      case 4: return "Maximum de places, tranquillité";
      default: return "Accès standard";
    }
  }

  void _sendPredefinedMessage(String message) {
    _messageController.text = message;
    _sendMessage();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: _buildProfessionalAppBar(),
      body: Column(
        children: [
          _buildEnhancedLiveStats(),
          _buildProfessionalQuickActions(),
          Expanded(child: _buildMessagesList()),
          _buildTypingIndicator(),
          _buildProfessionalMessageInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildProfessionalAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.black.withOpacity(0.1),
      leading: Container(
        margin: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: Row(
        children: [
          Stack(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.engineering, color: Colors.white, size: 20),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Consultant Parking Expert',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Service professionnel • Temps réel',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Color(0xFFFFB800).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: Icon(Icons.refresh, color: Color(0xFFFFB800)),
            onPressed: () {
              setState(() {
                _messages.clear();
              });
              _addProfessionalWelcomeMessage();
              _statsController.forward();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedLiveStats() {
    final stats = _getLocalStats();
    
    return AnimatedBuilder(
      animation: Listenable.merge([_statsController, _shimmerController]),
      builder: (context, child) {
        return Container(
          margin: EdgeInsets.all(16),
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF424242),
                Color(0xFF757575),
                Color(0xFF424242),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [0.0, 0.5, 1.0],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Color(0xFFFFB800).withOpacity(0.4),
                blurRadius: 20,
                offset: Offset(0, 10),
                spreadRadius: 2,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 15,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Color(0xFFFFB800).withOpacity(0.1),
                        Colors.transparent,
                      ],
                      begin: Alignment(-1.0 + _shimmerController.value * 2, -1.0),
                      end: Alignment(0.0 + _shimmerController.value * 2, 0.0),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.analytics, color: Colors.white, size: 20),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'TABLEAU DE BORD PROFESSIONNEL',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildProfessionalStatItem(
                          icon: Icons.local_parking,
                          label: 'Disponibles',
                          value: '${stats['availableSlots']}',
                          subtitle: '/${stats['totalSlots']} places',
                          color: Colors.white,
                        ),
                      ),
                      Container(
                        width: 2,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFFFFB800).withOpacity(0.5),
                              Colors.white.withOpacity(0.3),
                              Color(0xFFFF9500).withOpacity(0.5),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                      Expanded(
                        child: _buildProfessionalStatItem(
                          icon: Icons.electric_bolt,
                          label: 'Électriques',
                          value: '${stats['electricSlots']}',
                          subtitle: 'bornes actives',
                          color: Colors.white,
                        ),
                      ),
                      Container(
                        width: 2,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFFFFB800).withOpacity(0.5),
                              Colors.white.withOpacity(0.3),
                              Color(0xFFFF9500).withOpacity(0.5),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                      Expanded(
                        child: _buildProfessionalStatItem(
                          icon: Icons.trending_up,
                          label: 'Optimisation',
                          value: '${100 - stats['occupancyRate']}%',
                          subtitle: 'disponibilité',
                          color: Colors.white,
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

  Widget _buildProfessionalStatItem({
    required IconData icon,
    required String label,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Color(0xFFFFB800).withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Color(0xFFFFB800).withOpacity(0.5),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
        SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: color.withOpacity(0.8),
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: color.withOpacity(0.9),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildProfessionalQuickActions() {
    final suggestions = [
      {'emoji': '📊', 'label': 'Analyse complète', 'query': 'Analyse complète du parking'},
      {'emoji': '⚡', 'label': 'Places électriques', 'query': 'Où sont les places électriques disponibles ?'},
      {'emoji': '🏢', 'label': 'Meilleur étage', 'query': 'Quel est le meilleur étage actuellement ?'},
      {'emoji': '🚪', 'label': 'Près entrée', 'query': 'Quelles sont les places près de l\'entrée ?'},
      {'emoji': '⏱️', 'label': 'Temps estimé', 'query': 'Combien de temps pour se garer ?'},
      {'emoji': '📍', 'label': 'Plus proche', 'query': 'Quelle est la place la plus proche ?'},
    ];
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: BouncingScrollPhysics(),
        child: Row(
          children: [
            for (int i = 0; i < suggestions.length; i++) ...[
              _buildProfessionalActionChip(
                suggestions[i]['emoji']!,
                suggestions[i]['label']!,
                () => _sendPredefinedMessage(suggestions[i]['query']!),
              ),
              if (i < suggestions.length - 1) SizedBox(width: 10),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProfessionalActionChip(String emoji, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Color(0xFFFFB800).withOpacity(0.4),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessagesList() {
    return FadeTransition(
      opacity: _fadeController,
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.all(16),
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          return _buildProfessionalMessageBubble(_messages[index], index);
        },
      ),
    );
  }

  Widget _buildProfessionalMessageBubble(ChatMessage message, int index) {
    final isUser = message.isUser;
    
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) _buildProfessionalAvatarBot(),
          if (!isUser) SizedBox(width: 12),
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.82,
              ),
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: isUser
                    ? LinearGradient(
                        colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
                      )
                    : LinearGradient(
                        colors: [Colors.white, Colors.grey[50]!],
                      ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: isUser 
                        ? Color(0xFFFFB800).withOpacity(0.3)
                        : Colors.black.withOpacity(0.1),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
                border: !isUser ? Border.all(
                  color: Colors.grey[200]!,
                  width: 1,
                ) : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.messageType == MessageType.welcome)
                    _buildMessageTypeHeader("👨‍💼 Consultant Expert", Color(0xFFFFB800)),
                  if (message.messageType == MessageType.analysis)
                    _buildMessageTypeHeader("📊 Analyse Professionnelle", Colors.green),
                  if (message.messageType == MessageType.error)
                    _buildMessageTypeHeader("⚡ Service Local", Colors.orange),
                  
                  SelectableText(
                    message.text,
                    style: TextStyle(
                      color: isUser ? Colors.white : Colors.black87,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatTime(message.timestamp),
                        style: TextStyle(
                          color: isUser 
                              ? Colors.white.withOpacity(0.7)
                              : Colors.grey[500],
                          fontSize: 11,
                        ),
                      ),
                      if (!isUser && message.messageType != MessageType.welcome)
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                Clipboard.setData(ClipboardData(text: message.text));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Analyse copiée avec succès !'),
                                    duration: Duration(seconds: 2),
                                    backgroundColor: Color(0xFFFFB800),
                                  ),
                                );
                              },
                              child: Icon(
                                Icons.content_copy,
                                size: 16,
                                color: Colors.grey[400],
                              ),
                            ),
                            SizedBox(width: 10),
                            Icon(
                              Icons.verified,
                              size: 16,
                              color: Colors.green[400],
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isUser) SizedBox(width: 12),
          if (isUser) _buildProfessionalAvatarUser(),
        ],
      ),
    );
  }

  Widget _buildMessageTypeHeader(String title, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildProfessionalAvatarBot() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFFFB800).withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Icon(Icons.engineering, color: Colors.white, size: 20),
    );
  }

  Widget _buildProfessionalAvatarUser() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF424242), Color(0xFF212121)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF424242).withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Icon(Icons.person, color: Colors.white, size: 20),
    );
  }

  Widget _buildTypingIndicator() {
    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      height: _isTyping ? 70 : 0,
      child: _isTyping
          ? Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  _buildProfessionalAvatarBot(),
                  SizedBox(width: 12),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Row(
                              children: [
                                for (int i = 0; i < 3; i++)
                                  Container(
                                    margin: EdgeInsets.only(right: 4),
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: Color(0xFFFFB800).withOpacity(
                                        0.3 + 0.7 * 
                                        ((_pulseController.value + i * 0.3) % 1.0)
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Analyse professionnelle en cours...',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : Container(),
    );
  }

  Widget _buildProfessionalMessageInput() {
    return Container(
      padding: EdgeInsets.fromLTRB(12, 12, 12, 12), // Réduire le padding
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey[200]!, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end, // Alignement en bas
          children: [
            Container(
              padding: EdgeInsets.all(10), // Réduire le padding
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.add_circle_outline, color: Colors.white, size: 18),
            ),
            SizedBox(width: 8),
            Expanded(
              child: Container(
                constraints: BoxConstraints(maxHeight: 120), // Limiter la hauteur
                decoration: BoxDecoration(
                  color: Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: TextField(
                  controller: _messageController,
                  decoration: InputDecoration(
                    hintText: 'Posez votre question...',
                    hintStyle: TextStyle(color: Colors.grey[500], fontSize: 13),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    suffixIcon: _isLoading
                        ? Padding(
                            padding: EdgeInsets.all(10),
                            child: SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFFFB800),
                              ),
                            ),
                          )
                        : null,
                  ),
                  maxLines: 3, // Limiter à 3 lignes
                  minLines: 1,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                  enabled: !_isLoading,
                ),
              ),
            ),
            SizedBox(width: 8),
            GestureDetector(
              onTap: _isLoading ? null : _sendMessage,
              child: Container(
                width: 44, // Réduire la taille
                height: 44,
                decoration: BoxDecoration(
                  gradient: _isLoading 
                      ? null 
                      : LinearGradient(
                          colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
                        ),
                  color: _isLoading ? Colors.grey[300] : null,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: _isLoading ? null : [
                    BoxShadow(
                      color: Color(0xFFFFB800).withOpacity(0.3),
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }
}

// Modèles de données
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final MessageType messageType;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.messageType = MessageType.normal,
  });
}

enum MessageType {
  normal,
  welcome,
  analysis,
  error,
}

class ParkingSlotInfo {
  final bool isOccupied;
  final bool isElectric;

  ParkingSlotInfo({
    required this.isOccupied,
    required this.isElectric,
  });
}
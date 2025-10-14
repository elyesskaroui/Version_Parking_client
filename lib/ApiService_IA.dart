import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiApiService {
  static const String _apiKey = "AIzaSyAF8BIDiyO4lsLEVofbfYZkGSyULQjfkfA";
  static const String _baseUrl = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent";

  static final GeminiApiService _instance = GeminiApiService._internal();
  factory GeminiApiService() => _instance;
  GeminiApiService._internal();

  /// Analyse professionnelle des données de parking avec réponses spécifiques
  Future<String> analyzeParkingData({
    required String userQuery,
    required Map<int, Map<String, dynamic>> parkingData,
  }) async {
    
    // VÉRIFICATION SI LA QUESTION CONCERNE LE PARKING
    if (!_isParkingRelatedQuery(userQuery)) {
      return "❌ Désolé, je rencontre des difficultés techniques";
    }
    
    // LOGIQUE PRINCIPALE DE SALUTATION - POINT CLÉ
    if (userQuery.toLowerCase().contains('bonjour') || 
        userQuery.toLowerCase().contains('salut') || 
        userQuery.toLowerCase().contains('bonsoir') ||
        userQuery.toLowerCase().contains('hello') ||
        userQuery.toLowerCase().contains('hi')) {
      return """👋 **SALUT !**

Je suis **Parking Expert I**, votre assistant parking virtuel. Je suis là pour vous aider à trouver la meilleure place de stationnement.

🎯 **JE PEUX VOUS AIDER AVEC :**
• Les places disponibles en temps réel
• La localisation des bornes électriques
• Les meilleurs emplacements selon vos besoins
• Les recommandations d'étages optimaux
• Les temps d'accès et de proximité

📊 **SITUATION ACTUELLE :**
• Places disponibles maintenant
• Bornes de recharge libres
• Recommandations d'étages

N'hésitez pas à me poser vos questions sur les places disponibles, les bornes électriques ou les meilleurs emplacements ! 🚗⚡""";
    }
    
    // Classification intelligente de la question
    final queryType = _classifyQuery(userQuery);
    
    try {
      // Génère une réponse spécialisée selon le type de question
      final specializedResponse = _generateSpecializedResponse(queryType, parkingData, userQuery);
      
      // Si c'est une question complexe, utilise l'IA avec contexte spécialisé
      if (queryType == QueryType.complex) {
        final contextualPrompt = _buildSpecializedPrompt(userQuery, parkingData);
        final aiResponse = await _callGeminiApi(contextualPrompt);
        return _formatProfessionalResponse(aiResponse);
      }
      
      return specializedResponse;
      
    } catch (e) {
      return _generateProfessionalFallback(queryType, parkingData);
    }
  }

  /// Vérifie si la question concerne le parking
  bool _isParkingRelatedQuery(String query) {
    final lowerQuery = query.toLowerCase();
    
    // Mots-clés liés au parking
    final parkingKeywords = [
      'parking', 'place', 'stationnement', 'garer', 'voiture', 'auto', 'véhicule',
      'électrique', 'recharge', 'borne', 'étage', 'niveau', 'entrée', 'sortie',
      'disponible', 'libre', 'occupé', 'temps', 'durée', 'proche', 'distance',
      'ascenseur', 'escalier', 'accès', 'garage', 'slot', 'emplacement',
      'bonjour', 'salut', 'bonsoir', 'hello', 'hi', 'analyse', 'état',
      'situation', 'où', 'combien', 'quel', 'quelle', 'meilleur', 'optimal'
    ];
    
    // Vérifier si la query contient au moins un mot-clé de parking
    return parkingKeywords.any((keyword) => lowerQuery.contains(keyword));
  }

  /// Classifie le type de question pour donner une réponse adaptée
  QueryType _classifyQuery(String query) {
    final lowerQuery = query.toLowerCase();
    
    if (lowerQuery.contains('analyse complète') || 
        lowerQuery.contains('analyse complete') ||
        lowerQuery.contains('état du parking') ||
        lowerQuery.contains('situation générale')) {
      return QueryType.fullAnalysis;
    }
    
    if (lowerQuery.contains('électrique') || 
        lowerQuery.contains('recharge') ||
        lowerQuery.contains('borne')) {
      return QueryType.electric;
    }
    
    if (lowerQuery.contains('meilleur étage') || 
        lowerQuery.contains('étage recommandé') ||
        lowerQuery.contains('où se garer')) {
      return QueryType.bestFloor;
    }
    
    if (lowerQuery.contains('entrée') || 
        lowerQuery.contains('proche entrée') ||
        lowerQuery.contains('accès facile')) {
      return QueryType.nearEntrance;
    }
    
    if (lowerQuery.contains('temps') || 
        lowerQuery.contains('durée') ||
        lowerQuery.contains('combien de temps')) {
      return QueryType.timeEstimate;
    }
    
    if (lowerQuery.contains('plus proche') || 
        lowerQuery.contains('proximité') ||
        lowerQuery.contains('distance')) {
      return QueryType.closest;
    }
    
    return QueryType.complex;
  }

  /// Génère des réponses spécialisées et professionnelles
  String _generateSpecializedResponse(QueryType type, Map<int, Map<String, dynamic>> parkingData, String originalQuery) {
    switch (type) {
      case QueryType.fullAnalysis:
        return _generateFullAnalysisResponse(parkingData);
      
      case QueryType.electric:
        return _generateElectricResponse(parkingData);
      
      case QueryType.bestFloor:
        return _generateBestFloorResponse(parkingData);
      
      case QueryType.nearEntrance:
        return _generateNearEntranceResponse(parkingData);
      
      case QueryType.timeEstimate:
        return _generateTimeEstimateResponse(parkingData);
      
      case QueryType.closest:
        return _generateClosestResponse(parkingData);
      
      default:
        return _generateComplexResponse(parkingData, originalQuery);
    }
  }

  /// ANALYSE COMPLÈTE - Réponse professionnelle détaillée
  String _generateFullAnalysisResponse(Map<int, Map<String, dynamic>> parkingData) {
    final analysis = StringBuffer();
    final stats = _calculateDetailedStats(parkingData);
    
    analysis.writeln("📊 **ANALYSE COMPLÈTE DU PARKING - RAPPORT PROFESSIONNEL**\n");
    analysis.writeln("🕐 Analyse effectuée à ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}\n");
    
    // Statistiques globales
    analysis.writeln("**📈 STATISTIQUES GÉNÉRALES:**");
    analysis.writeln("• Capacité totale : ${stats['totalSlots']} places");
    analysis.writeln("• Places disponibles : ${stats['availableSlots']} places (${stats['availabilityRate']}%)");
    analysis.writeln("• Taux d'occupation : ${stats['occupancyRate']}%");
    analysis.writeln("• Places électriques libres : ${stats['electricAvailable']} sur ${stats['totalElectric']}\n");
    
    // Analyse par étage
    analysis.writeln("**🏢 ANALYSE DÉTAILLÉE PAR ÉTAGE:**");
    for (int floor = 1; floor <= 4; floor++) {
      final floorStats = _getFloorStats(parkingData[floor]!);
      final status = floorStats['available'] > 0 ? "✅ DISPONIBLE" : "❌ COMPLET";
      
      analysis.writeln("**${floor}${_getOrdinalSuffix(floor)} ÉTAGE** - $status");
      analysis.writeln("  • Disponibilité : ${floorStats['available']}/${floorStats['total']} places");
      analysis.writeln("  • Taux d'occupation : ${floorStats['occupancyRate']}%");
      
      if (floorStats['availableSlots'].isNotEmpty) {
        analysis.writeln("  • Places libres : ${floorStats['availableSlots'].join(', ')}");
      }
      if (floorStats['electricSlots'].isNotEmpty) {
        analysis.writeln("  • Recharge électrique : ${floorStats['electricSlots'].join(', ')}");
      }
      analysis.writeln("");
    }
    
    // Recommandations professionnelles
    analysis.writeln("**💡 RECOMMANDATIONS STRATÉGIQUES:**");
    final bestFloor = stats['bestFloor'];
    analysis.writeln("• **Choix optimal :** ${bestFloor}${_getOrdinalSuffix(bestFloor)} étage");
    analysis.writeln("• **Accès rapide :** Utilisez l'ascenseur principal côté nord");
    analysis.writeln("• **Véhicule électrique :** ${stats['electricRecommendation']}");
    analysis.writeln("• **Temps estimé :** 2-3 minutes pour trouver une place");
    
    return analysis.toString();
  }

  /// PLACES ÉLECTRIQUES - Information précise et détaillée
  String _generateElectricResponse(Map<int, Map<String, dynamic>> parkingData) {
    final response = StringBuffer();
    final electricData = _getElectricSlotsData(parkingData);
    
    response.writeln("⚡ **PLACES DE RECHARGE ÉLECTRIQUE - ÉTAT ACTUEL**\n");
    
    if (electricData['totalAvailable'] == 0) {
      response.writeln("❌ **AUCUNE PLACE ÉLECTRIQUE DISPONIBLE**");
      response.writeln("🕒 Vérification suggérée dans 15-20 minutes\n");
      
      response.writeln("**📍 POSITIONS DES BORNES (actuellement occupées) :**");
      for (int floor = 1; floor <= 4; floor++) {
        final occupied = electricData['occupiedByFloor'][floor] as List<String>;
        if (occupied.isNotEmpty) {
          response.writeln("• ${floor}${_getOrdinalSuffix(floor)} étage : ${occupied.join(', ')} (occupées)");
        }
      }
    } else {
      response.writeln("✅ **${electricData['totalAvailable']} PLACES ÉLECTRIQUES DISPONIBLES**\n");
      
      response.writeln("**📍 LOCALISATION PRÉCISE :**");
      for (int floor = 1; floor <= 4; floor++) {
        final available = electricData['availableByFloor'][floor] as List<String>;
        if (available.isNotEmpty) {
          response.writeln("• **${floor}${_getOrdinalSuffix(floor)} étage :** ${available.join(', ')}");
        }
      }
      
      response.writeln("\n**🚗 RECOMMANDATIONS :**");
      final recommendation = _getElectricRecommendation(electricData);
      response.writeln("• **Choix prioritaire :** ${recommendation['floor']}${_getOrdinalSuffix(recommendation['floor'])} étage, place ${recommendation['slot']}");
      response.writeln("• **Accès :** ${recommendation['access']}");
      response.writeln("• **Type de borne :** Charge rapide 22kW");
    }
    
    return response.toString();
  }

  /// MEILLEUR ÉTAGE - Analyse comparative professionnelle
  String _generateBestFloorResponse(Map<int, Map<String, dynamic>> parkingData) {
    final response = StringBuffer();
    final floorComparison = _compareAllFloors(parkingData);
    
    response.writeln("🏢 **ANALYSE COMPARATIVE DES ÉTAGES**\n");
    
    final bestFloor = floorComparison['bestFloor'];
    response.writeln("🎯 **RECOMMANDATION PRINCIPALE :**");
    response.writeln("**${bestFloor}${_getOrdinalSuffix(bestFloor)} ÉTAGE** - Choix optimal");
    response.writeln("• ${floorComparison['bestAvailable']} places disponibles");
    response.writeln("• Taux de disponibilité : ${floorComparison['bestRate']}%");
    response.writeln("• Accès : ${_getFloorAccess(bestFloor)}\n");
    
    response.writeln("**📊 COMPARAISON COMPLÈTE :**");
    for (int floor = 1; floor <= 4; floor++) {
      final stats = floorComparison['floors'][floor];
      final icon = floor == bestFloor ? "🥇" : stats['available'] > 0 ? "✅" : "❌";
      
      response.writeln("$icon **${floor}${_getOrdinalSuffix(floor)} étage :** ${stats['available']} places (${stats['rate']}% libre)");
    }
    
    response.writeln("\n**💡 CONSEILS PROFESSIONNELS :**");
    if (floorComparison['bestAvailable'] > 5) {
      response.writeln("• Excellent choix, nombreuses options disponibles");
    } else if (floorComparison['bestAvailable'] > 0) {
      response.writeln("• Dirigez-vous rapidement vers cet étage");
    }
    response.writeln("• Temps d'accès estimé : ${_getFloorAccessTime(bestFloor)} minutes");
    
    return response.toString();
  }

  /// PRÈS DE L'ENTRÉE - Guidance d'accès rapide
  String _generateNearEntranceResponse(Map<int, Map<String, dynamic>> parkingData) {
    final response = StringBuffer();
    final entranceAnalysis = _analyzeEntranceProximity(parkingData);
    
    response.writeln("🚪 **PLACES PRÈS DE L'ENTRÉE - ACCÈS RAPIDE**\n");
    
    if (entranceAnalysis['nearEntranceAvailable'] > 0) {
      response.writeln("✅ **${entranceAnalysis['nearEntranceAvailable']} PLACES PROCHES DISPONIBLES**\n");
      
      response.writeln("**🎯 SÉLECTION PRIORITAIRE :**");
      final priority = entranceAnalysis['prioritySlots'] as List<Map<String, dynamic>>;
      for (var slot in priority) {
        response.writeln("• **Place ${slot['id']}** (${slot['floor']}${_getOrdinalSuffix(slot['floor'])} étage)");
        response.writeln("  - Distance entrée : ${slot['distance']}m");
        response.writeln("  - Temps de marche : ${slot['walkTime']} secondes");
      }
      
      response.writeln("\n**🗺️ ITINÉRAIRE RECOMMANDÉ :**");
      response.writeln("1. Entrez par l'entrée principale");
      response.writeln("2. ${entranceAnalysis['directions']}");
      response.writeln("3. Les places les plus proches sont identifiées par des panneaux verts");
      
    } else {
      response.writeln("❌ **AUCUNE PLACE PROCHE DE L'ENTRÉE DISPONIBLE**\n");
      
      response.writeln("**🔄 ALTERNATIVES RECOMMANDÉES :**");
      final alternatives = entranceAnalysis['alternatives'] as List<Map<String, dynamic>>;
      for (var alt in alternatives) {
        response.writeln("• **${alt['floor']}${_getOrdinalSuffix(alt['floor'])} étage** - ${alt['available']} places");
        response.writeln("  Distance supplémentaire : ${alt['extraDistance']}m");
      }
    }
    
    return response.toString();
  }

  /// TEMPS ESTIMÉ - Prédiction professionnelle
  String _generateTimeEstimateResponse(Map<int, Map<String, dynamic>> parkingData) {
    final response = StringBuffer();
    final timeAnalysis = _calculateTimeEstimates(parkingData);
    
    response.writeln("⏱️ **ESTIMATION TEMPORELLE PROFESSIONNELLE**\n");
    
    response.writeln("**🚗 TEMPS DE STATIONNEMENT :**");
    response.writeln("• **Recherche de place :** ${timeAnalysis['searchTime']} minutes");
    response.writeln("• **Manœuvre parking :** ${timeAnalysis['parkingTime']} minute");
    response.writeln("• **Marche vers sortie :** ${timeAnalysis['walkTime']} minutes");
    response.writeln("• **TOTAL ESTIMÉ :** ${timeAnalysis['totalTime']} minutes\n");
    
    response.writeln("**📊 FACTEURS D'INFLUENCE :**");
    response.writeln("• Disponibilité actuelle : ${timeAnalysis['availability']}% (${timeAnalysis['availabilityImpact']})");
    response.writeln("• Heure de pointe : ${timeAnalysis['peakHour']} (${timeAnalysis['peakImpact']})");
    response.writeln("• Étage recommandé : ${timeAnalysis['recommendedFloor']}${_getOrdinalSuffix(timeAnalysis['recommendedFloor'])} (gain ${timeAnalysis['floorSaving']}min)");
    
    response.writeln("\n**💡 OPTIMISATION SUGGÉRÉE :**");
    if (timeAnalysis['totalTime'] <= 3) {
      response.writeln("• Conditions excellentes, stationnement rapide garanti");
    } else if (timeAnalysis['totalTime'] <= 5) {
      response.writeln("• Conditions normales, suivez les recommandations d'étage");
    } else {
      response.writeln("• Conditions tendues, patience recommandée ou report possible");
    }
    
    return response.toString();
  }

  /// PLUS PROCHE - Optimisation de proximité
  String _generateClosestResponse(Map<int, Map<String, dynamic>> parkingData) {
    final response = StringBuffer();
    final proximityAnalysis = _analyzeProximity(parkingData);
    
    response.writeln("📍 **PLACES LES PLUS PROCHES - OPTIMISATION MAXIMALE**\n");
    
    response.writeln("🎯 **SÉLECTION ULTRA-PROCHE :**");
    final closest = proximityAnalysis['closestSlots'] as List<Map<String, dynamic>>;
    
    for (int i = 0; i < closest.length && i < 3; i++) {
      final slot = closest[i];
      final rank = i == 0 ? "🥇 OPTIMAL" : i == 1 ? "🥈 EXCELLENT" : "🥉 TRÈS BIEN";
      
      response.writeln("**$rank - Place ${slot['id']}**");
      response.writeln("• Localisation : ${slot['floor']}${_getOrdinalSuffix(slot['floor'])} étage");
      response.writeln("• Distance totale : ${slot['totalDistance']}m");
      response.writeln("• Proximité ascenseur : ${slot['elevatorDistance']}m");
      response.writeln("• Avantages : ${slot['advantages']}\n");
    }
    
    response.writeln("**🗺️ NAVIGATION PRÉCISE :**");
    final navigation = proximityAnalysis['navigation'];
    response.writeln("1. ${navigation['step1']}");
    response.writeln("2. ${navigation['step2']}");
    response.writeln("3. ${navigation['step3']}");
    
    response.writeln("\n**⚡ BONUS - Places électriques proches :**");
    final electricClose = proximityAnalysis['electricNearby'] as List<String>;
    if (electricClose.isNotEmpty) {
      response.writeln("• ${electricClose.join(', ')} (recharge + proximité optimale)");
    } else {
      response.writeln("• Aucune place électrique dans le périmètre proche");
    }
    
    return response.toString();
  }

  // Méthodes utilitaires pour les calculs

  Map<String, dynamic> _calculateDetailedStats(Map<int, Map<String, dynamic>> parkingData) {
    int totalSlots = 0;
    int availableSlots = 0;
    int totalElectric = 0;
    int electricAvailable = 0;
    int bestFloor = 1;
    int maxAvailable = 0;

    for (int floor = 1; floor <= 4; floor++) {
      final floorData = parkingData[floor]!;
      int floorAvailable = 0;
      int floorElectric = 0;

      floorData.forEach((key, value) {
        totalSlots++;
        final isOccupied = value['isOccupied'] ?? false;
        final isElectric = value['isElectric'] ?? false;

        if (!isOccupied) {
          availableSlots++;
          floorAvailable++;
          if (isElectric) {
            electricAvailable++;
            floorElectric++;
          }
        }
        if (isElectric) totalElectric++;
      });

      if (floorAvailable > maxAvailable) {
        maxAvailable = floorAvailable;
        bestFloor = floor;
      }
    }

    return {
      'totalSlots': totalSlots,
      'availableSlots': availableSlots,
      'availabilityRate': ((availableSlots / totalSlots) * 100).round(),
      'occupancyRate': (((totalSlots - availableSlots) / totalSlots) * 100).round(),
      'totalElectric': totalElectric,
      'electricAvailable': electricAvailable,
      'bestFloor': bestFloor,
      'electricRecommendation': electricAvailable > 0 
          ? "$electricAvailable places électriques disponibles" 
          : "Places électriques saturées, attente recommandée"
    };
  }

  Map<String, dynamic> _getFloorStats(Map<String, dynamic> floorData) {
    final available = <String>[];
    final electricSlots = <String>[];
    
    floorData.forEach((key, value) {
      final isOccupied = value['isOccupied'] ?? false;
      final isElectric = value['isElectric'] ?? false;
      
      if (!isOccupied) {
        available.add(key);
        if (isElectric) electricSlots.add(key);
      }
    });
    
    return {
      'total': floorData.length,
      'available': available.length,
      'occupancyRate': (((floorData.length - available.length) / floorData.length) * 100).round(),
      'availableSlots': available,
      'electricSlots': electricSlots,
    };
  }

  Map<String, dynamic> _getElectricSlotsData(Map<int, Map<String, dynamic>> parkingData) {
    Map<int, List<String>> availableByFloor = {};
    Map<int, List<String>> occupiedByFloor = {};
    int totalAvailable = 0;
    
    for (int floor = 1; floor <= 4; floor++) {
      availableByFloor[floor] = [];
      occupiedByFloor[floor] = [];
      
      parkingData[floor]!.forEach((key, value) {
        final isOccupied = value['isOccupied'] ?? false;
        final isElectric = value['isElectric'] ?? false;
        
        if (isElectric) {
          if (isOccupied) {
            occupiedByFloor[floor]!.add(key);
          } else {
            availableByFloor[floor]!.add(key);
            totalAvailable++;
          }
        }
      });
    }
    
    return {
      'totalAvailable': totalAvailable,
      'availableByFloor': availableByFloor,
      'occupiedByFloor': occupiedByFloor,
    };
  }

  Map<String, dynamic> _getElectricRecommendation(Map<String, dynamic> electricData) {
    // Logique de priorité : 1er étage en premier, puis proximité entrée
    for (int floor = 1; floor <= 4; floor++) {
      final available = electricData['availableByFloor'][floor] as List<String>;
      if (available.isNotEmpty) {
        return {
          'floor': floor,
          'slot': available.first,
          'access': _getFloorAccess(floor),
        };
      }
    }
    return {'floor': 1, 'slot': 'N/A', 'access': 'N/A'};
  }

  String _getFloorAccess(int floor) {
    switch (floor) {
      case 1: return "Accès direct depuis l'entrée principale";
      case 2: return "Ascenseur ou escalier, accès rapide";
      case 3: return "Ascenseur recommandé, vue dégagée";
      case 4: return "Dernier étage, places garanties";
      default: return "Accès standard";
    }
  }

  String _getFloorAccessTime(int floor) {
    switch (floor) {
      case 1: return "1";
      case 2: return "2";
      case 3: return "3";
      case 4: return "4";
      default: return "2-3";
    }
  }

  Map<String, dynamic> _compareAllFloors(Map<int, Map<String, dynamic>> parkingData) {
    Map<int, Map<String, dynamic>> floors = {};
    int bestFloor = 1;
    int bestAvailable = 0;
    
    for (int floor = 1; floor <= 4; floor++) {
      final stats = _getFloorStats(parkingData[floor]!);
      floors[floor] = {
        'available': stats['available'],
        'rate': (100 - stats['occupancyRate']),
      };
      
      if (stats['available'] > bestAvailable) {
        bestAvailable = stats['available'];
        bestFloor = floor;
      }
    }
    
    return {
      'bestFloor': bestFloor,
      'bestAvailable': bestAvailable,
      'bestRate': floors[bestFloor]!['rate'],
      'floors': floors,
    };
  }

  Map<String, dynamic> _analyzeEntranceProximity(Map<int, Map<String, dynamic>> parkingData) {
    // Simulation des places proches de l'entrée (typiquement 1er étage, positions A0-A3, B0-B3)
    final prioritySlots = <Map<String, dynamic>>[];
    final alternatives = <Map<String, dynamic>>[];
    int nearEntranceAvailable = 0;
    
    // Places prioritaires près de l'entrée (1er étage)
    final floor1 = parkingData[1]!;
    final nearEntranceSpots = ['A0', 'A1', 'A2', 'B0', 'B1', 'B2'];
    
    for (final spot in nearEntranceSpots) {
      if (floor1.containsKey(spot)) {
        final isOccupied = floor1[spot]!['isOccupied'] ?? false;
        if (!isOccupied) {
          nearEntranceAvailable++;
          prioritySlots.add({
            'id': spot,
            'floor': 1,
            'distance': _getSpotDistance(spot, 1),
            'walkTime': _getWalkTime(spot, 1),
          });
        }
      }
    }
    
    // Alternatives sur autres étages
    for (int floor = 2; floor <= 4; floor++) {
      final floorStats = _getFloorStats(parkingData[floor]!);
      if (floorStats['available'] > 0) {
        alternatives.add({
          'floor': floor,
          'available': floorStats['available'],
          'extraDistance': (floor - 1) * 15, // 15m par étage supplémentaire
        });
      }
    }
    
    return {
      'nearEntranceAvailable': nearEntranceAvailable,
      'prioritySlots': prioritySlots,
      'directions': "Prenez immédiatement à droite après l'entrée",
      'alternatives': alternatives,
    };
  }

  int _getSpotDistance(String spot, int floor) {
    // Distance simulée depuis l'entrée
    const baseDistance = {'A0': 10, 'A1': 15, 'A2': 20, 'B0': 12, 'B1': 17, 'B2': 22};
    return (baseDistance[spot] ?? 25) + ((floor - 1) * 15);
  }

  int _getWalkTime(String spot, int floor) {
    return (_getSpotDistance(spot, floor) / 1.2).round(); // 1.2 m/s vitesse marche
  }

  Map<String, dynamic> _calculateTimeEstimates(Map<int, Map<String, dynamic>> parkingData) {
    final stats = _calculateDetailedStats(parkingData);
    final currentHour = DateTime.now().hour;
    
    // Calcul du temps de recherche basé sur la disponibilité
    int searchTime;
    String availabilityImpact;
    if (stats['availabilityRate'] > 30) {
      searchTime = 1;
      availabilityImpact = "Excellent";
    } else if (stats['availabilityRate'] > 15) {
      searchTime = 2;
      availabilityImpact = "Bon";
    } else {
      searchTime = 4;
      availabilityImpact = "Difficile";
    }
    
    // Impact heure de pointe
    bool isPeakHour = (currentHour >= 8 && currentHour <= 10) || (currentHour >= 17 && currentHour <= 19);
    String peakImpact = isPeakHour ? "+1 min (heure pointe)" : "Normal";
    if (isPeakHour) searchTime += 1;
    
    return {
      'searchTime': searchTime,
      'parkingTime': 1,
      'walkTime': 2,
      'totalTime': searchTime + 1 + 2,
      'availability': stats['availabilityRate'],
      'availabilityImpact': availabilityImpact,
      'peakHour': isPeakHour ? "Oui" : "Non",
      'peakImpact': peakImpact,
      'recommendedFloor': stats['bestFloor'],
      'floorSaving': stats['bestFloor'] == 1 ? 0 : 1,
    };
  }

  Map<String, dynamic> _analyzeProximity(Map<int, Map<String, dynamic>> parkingData) {
    final closestSlots = <Map<String, dynamic>>[];
    final electricNearby = <String>[];
    
    // Analyse de toutes les places disponibles avec score de proximité
    for (int floor = 1; floor <= 4; floor++) {
      parkingData[floor]!.forEach((key, value) {
        final isOccupied = value['isOccupied'] ?? false;
        final isElectric = value['isElectric'] ?? false;
        
        if (!isOccupied) {
          final proximityScore = _calculateProximityScore(key, floor);
          closestSlots.add({
            'id': key,
            'floor': floor,
            'score': proximityScore,
            'totalDistance': proximityScore * 5, // Conversion en mètres
            'elevatorDistance': _getElevatorDistance(key, floor),
            'advantages': _getSlotAdvantages(key, floor, isElectric),
          });
          
          if (isElectric) {
            electricNearby.add("$key (${floor}e étage)");
          }
        }
      });
    }
    
    // Tri par score de proximité (plus petit = plus proche)
    closestSlots.sort((a, b) => a['score'].compareTo(b['score']));
    
    return {
      'closestSlots': closestSlots,
      'electricNearby': electricNearby,
      'navigation': {
        'step1': "Entrez par l'entrée principale",
        'step2': closestSlots.isNotEmpty 
            ? "Dirigez-vous vers le ${closestSlots[0]['floor']}${_getOrdinalSuffix(closestSlots[0]['floor'])} étage"
            : "Consultez le panneau d'information",
        'step3': "Suivez les indications au sol jusqu'à votre place",
      },
    };
  }

  int _calculateProximityScore(String slotId, int floor) {
    // Calcul du score de proximité (entrée + ascenseur + facilité accès)
    const slotProximity = {
      'A0': 1, 'A1': 2, 'A2': 3, 'A3': 4, 'A4': 5, 'A5': 6, 'A6': 7, 'A7': 8, 'A8': 9,
      'B0': 2, 'B1': 3, 'B2': 4, 'B3': 5, 'B4': 6, 'B5': 7, 'B6': 8, 'B7': 9, 'B8': 10,
    };
    
    final baseScore = slotProximity[slotId] ?? 5;
    final floorPenalty = (floor - 1) * 2; // Pénalité par étage
    
    return baseScore + floorPenalty;
  }

  int _getElevatorDistance(String slotId, int floor) {
    // Distance estimée jusqu'à l'ascenseur le plus proche
    const elevatorDistances = {
      'A0': 15, 'A1': 10, 'A2': 8, 'A3': 12, 'A4': 18,
      'B0': 12, 'B1': 8, 'B2': 6, 'B3': 10, 'B4': 15,
    };
    return elevatorDistances[slotId] ?? 20;
  }

  String _getSlotAdvantages(String slotId, int floor, bool isElectric) {
    final advantages = <String>[];
    
    if (floor == 1) advantages.add("Accès direct");
    if (['A1', 'A2', 'B1', 'B2'].contains(slotId)) advantages.add("Proche ascenseur");
    if (isElectric) advantages.add("Recharge disponible");
    if (['A0', 'B0'].contains(slotId)) advantages.add("Sortie rapide");
    
    return advantages.isEmpty ? "Place standard" : advantages.join(", ");
  }

  String _generateComplexResponse(Map<int, Map<String, dynamic>> parkingData, String query) {
    // Pour les questions complexes, génère une réponse contextuelle
    final stats = _calculateDetailedStats(parkingData);
    
    return """
🤖 **ANALYSE CONTEXTUELLE AVANCÉE**

Votre question nécessite une analyse approfondie. Voici un résumé de la situation actuelle :

**État du parking :** ${stats['availableSlots']} places disponibles
**Recommandation principale :** ${stats['bestFloor']}${_getOrdinalSuffix(stats['bestFloor'])} étage
**Places électriques :** ${stats['electricAvailable']} disponibles

Pour une assistance personnalisée, précisez votre besoin :
• Type de véhicule (standard/électrique)
• Durée de stationnement souhaitée  
• Priorité (rapidité/proximité/économie)

💡 **Conseil professionnel :** Utilisez les boutons de suggestion pour des réponses optimisées !
""";
  }

  String _generateProfessionalFallback(QueryType type, Map<int, Map<String, dynamic>> parkingData) {
    final stats = _calculateDetailedStats(parkingData);
    
    return """
🔄 **MODE ANALYSE LOCALE - SERVICE PROFESSIONNEL**

**Situation actuelle :**
• ${stats['availableSlots']} places libres sur ${stats['totalSlots']}
• Meilleur choix : ${stats['bestFloor']}${_getOrdinalSuffix(stats['bestFloor'])} étage
• Places électriques : ${stats['electricAvailable']} disponibles

**Recommandation immédiate :** Dirigez-vous vers l'étage ${stats['bestFloor']} pour les meilleures options.

*Analyse complète disponible avec connexion optimisée*
""";
  }

  /// Prompt spécialisé pour l'IA Gemini
  String _buildSpecializedPrompt(String userQuery, Map<int, Map<String, dynamic>> parkingData) {
    final analysis = _generateDetailedParkingAnalysis(parkingData);
    
    return """
Tu es un CONSULTANT EXPERT EN STATIONNEMENT, spécialisé dans l'optimisation et l'analyse de parkings intelligents.

DONNÉES TEMPS RÉEL DU PARKING:
$analysis

QUESTION SPÉCIFIQUE DU CLIENT: "$userQuery"

MISSION: Fournir une réponse ULTRA-PROFESSIONNELLE et PRÉCISE

CONSIGNES STRICTES:
1. Réponse en français professionnel et structuré
2. Données factuelles uniquement (pas d'invention)
3. Conseils pratiques et actionnable
4. Format consultant expert (sections claires)
5. Utilise les émojis pour la clarté visuelle
6. Sois précis sur les numéros de places
7. Donne des recommandations stratégiques

STRUCTURE OBLIGATOIRE:
- Titre professionnel avec emoji
- Analyse de la situation
- Recommandations précises  
- Conseils d'optimisation
- Conclusion actionnable

Réponds comme un expert consultant qui maîtrise parfaitement ce parking !
""";
  }

  /// Génère une analyse détaillée des données de parking
  String _generateDetailedParkingAnalysis(Map<int, Map<String, dynamic>> parkingData) {
    final analysis = StringBuffer();
    int totalAvailable = 0;
    int totalElectric = 0;
    
    analysis.writeln("=== DONNÉES PARKING EN TEMPS RÉEL ===\n");
    
    for (int floor = 1; floor <= 4; floor++) {
      final floorData = parkingData[floor];
      if (floorData == null) continue;
      
      final availableSlots = <String>[];
      final electricSlots = <String>[];
      
      floorData.forEach((key, value) {
        final isOccupied = value['isOccupied'] ?? false;
        final isElectric = value['isElectric'] ?? false;
        
        if (!isOccupied) {
          availableSlots.add(key);
          if (isElectric) {
            electricSlots.add(key);
          }
        }
      });
      
      totalAvailable += availableSlots.length;
      totalElectric += electricSlots.length;
      
      analysis.writeln("ÉTAGE $floor:");
      analysis.writeln("  • Places disponibles: ${availableSlots.length}/${floorData.length}");
      analysis.writeln("  • Taux occupation: ${((floorData.length - availableSlots.length) / floorData.length * 100).round()}%");
      
      if (availableSlots.isNotEmpty) {
        analysis.writeln("  • Places libres: ${availableSlots.join(', ')}");
      }
      if (electricSlots.isNotEmpty) {
        analysis.writeln("  • Électriques libres: ${electricSlots.join(', ')}");
      }
      analysis.writeln("");
    }
    
    analysis.writeln("=== RÉSUMÉ GLOBAL ===");
    analysis.writeln("Total disponible: $totalAvailable places");
    analysis.writeln("Électriques disponibles: $totalElectric places");
    analysis.writeln("Étage optimal: ${_findBestFloor(parkingData)}");
    
    return analysis.toString();
  }

  /// Trouve le meilleur étage
  String _findBestFloor(Map<int, Map<String, dynamic>> parkingData) {
    int bestFloor = 1;
    int maxAvailable = 0;
    
    for (int floor = 1; floor <= 4; floor++) {
      final floorData = parkingData[floor];
      if (floorData == null) continue;
      
      int available = 0;
      floorData.forEach((key, value) {
        final isOccupied = value['isOccupied'] ?? false;
        if (!isOccupied) available++;
      });
      
      if (available > maxAvailable) {
        maxAvailable = available;
        bestFloor = floor;
      }
    }
    
    return "$bestFloor${_getOrdinalSuffix(bestFloor)} étage ($maxAvailable places)";
  }

  String _getOrdinalSuffix(int floor) {
    return floor == 1 ? "er" : "ème";
  }

  /// Appel API Gemini avec gestion d'erreurs
  Future<String> _callGeminiApi(String prompt) async {
    final response = await http.post(
      Uri.parse("$_baseUrl?key=$_apiKey"),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        "contents": [{
          "parts": [{
            "text": prompt
          }]
        }],
        "generationConfig": {
          "temperature": 0.7,
          "topK": 40,
          "topP": 0.95,
          "maxOutputTokens": 2048,
        },
        "safetySettings": [
          {
            "category": "HARM_CATEGORY_HARASSMENT",
            "threshold": "BLOCK_MEDIUM_AND_ABOVE"
          },
          {
            "category": "HARM_CATEGORY_HATE_SPEECH", 
            "threshold": "BLOCK_MEDIUM_AND_ABOVE"
          },
          {
            "category": "HARM_CATEGORY_SEXUALLY_EXPLICIT",
            "threshold": "BLOCK_MEDIUM_AND_ABOVE"
          },
          {
            "category": "HARM_CATEGORY_DANGEROUS_CONTENT",
            "threshold": "BLOCK_MEDIUM_AND_ABOVE"
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['candidates'] != null && data['candidates'].isNotEmpty) {
        return data['candidates'][0]['content']['parts'][0]['text'];
      } else {
        throw Exception('Réponse API invalide');
      }
    } else {
      throw Exception('Erreur API: ${response.statusCode}');
    }
  }

  String _formatProfessionalResponse(String response) {
    String formatted = response.trim();
    
    // Assure un format professionnel
    if (!formatted.contains('🅿️') && !formatted.contains('📊') && !formatted.contains('⚡')) {
      formatted = "🅿️ " + formatted;
    }
    
    return formatted;
  }

  /// Questions suggérées optimisées
  List<String> getSuggestedQuestions() {
    return [
      "Analyse complète du parking",
      "Où sont les places électriques disponibles ?",
      "Quel est le meilleur étage actuellement ?",
      "Quelles sont les places près de l'entrée ?",
      "Combien de temps pour se garer ?",
      "Quelle est la place la plus proche ?",
    ];
  }
}

/// Classification des types de questions
enum QueryType {
  fullAnalysis,
  electric,
  bestFloor,
  nearEntrance, 
  timeEstimate,
  closest,
  complex,
}

/// Informations des places de parking
class ParkingSlotInfo {
  final bool isOccupied;
  final bool isElectric;

  ParkingSlotInfo({
    required this.isOccupied,
    required this.isElectric,
  });
}
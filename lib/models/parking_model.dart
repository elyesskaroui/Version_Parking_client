import 'package:latlong2/latlong.dart';

class ParkingZone {
  final String id;
  final String name;
  final LatLng centerLocation;
  final List<ParkingSpot> parkings;

  ParkingZone({
    required this.id,
    required this.name,
    required this.centerLocation,
    required this.parkings,
  });

  int get totalSpots => parkings.fold(0, (sum, p) => sum + p.totalSpots);
  int get availableSpots => parkings.fold(0, (sum, p) => sum + p.availableSpots);
  double get occupancyRate => totalSpots > 0 ? (totalSpots - availableSpots) / totalSpots : 0;
}

class ParkingSpot {
  final String id;
  final String name;
  final String zoneId;
  final String zoneName;
  final LatLng location;
  final int totalSpots;
  final int availableSpots;
  final double pricePerHour;
  final bool isOpen24h;
  final String openingHours;
  final List<String> features;

  ParkingSpot({
    required this.id,
    required this.name,
    required this.zoneId,
    required this.zoneName,
    required this.location,
    required this.totalSpots,
    required this.availableSpots,
    required this.pricePerHour,
    this.isOpen24h = false,
    this.openingHours = '8:00 - 20:00',
    this.features = const [],
  });

  bool get hasAvailability => availableSpots > 0;
  
  String get availabilityStatus {
    if (availableSpots == 0) return 'Complet';
    if (availableSpots < 5) return 'Limité';
    return 'Disponible';
  }

  double get occupancyRate => (totalSpots - availableSpots) / totalSpots;
}

// Données de démonstration pour différentes zones de Tunisie
class ParkingData {
  static List<ParkingZone> getAllZones() {
    return [
      // La Marsa
      ParkingZone(
        id: 'marsa',
        name: 'La Marsa',
        centerLocation: const LatLng(36.8785, 10.3247),
        parkings: [
          ParkingSpot(
            id: 'marsa_1',
            name: 'Parking La Marsa Plage',
            zoneId: 'marsa',
            zoneName: 'La Marsa',
            location: const LatLng(36.8785, 10.3247),
            totalSpots: 120,
            availableSpots: 45,
            pricePerHour: 1.0,
            isOpen24h: true,
            features: ['Sécurisé', 'Près de la plage', 'Éclairé'],
          ),
          ParkingSpot(
            id: 'marsa_2',
            name: 'Parking Centre La Marsa',
            zoneId: 'marsa',
            zoneName: 'La Marsa',
            location: const LatLng(36.8765, 10.3260),
            totalSpots: 80,
            availableSpots: 12,
            pricePerHour: 1.0,
            openingHours: '7:00 - 22:00',
            features: ['Centre commercial', 'Couvert'],
          ),
          ParkingSpot(
            id: 'marsa_3',
            name: 'Parking Corniche',
            zoneId: 'marsa',
            zoneName: 'La Marsa',
            location: const LatLng(36.8795, 10.3230),
            totalSpots: 60,
            availableSpots: 28,
            pricePerHour: 1.0,
            isOpen24h: true,
            features: ['Vue mer', 'Restaurants à proximité'],
          ),
        ],
      ),

      // Gammarth/Ghazala
      ParkingZone(
        id: 'gammarth',
        name: 'Gammarth / Ghazala',
        centerLocation: const LatLng(36.9128, 10.3117),
        parkings: [
          ParkingSpot(
            id: 'gammarth_1',
            name: 'Parking Ghazala Mall',
            zoneId: 'gammarth',
            zoneName: 'Gammarth / Ghazala',
            location: const LatLng(36.9128, 10.3117),
            totalSpots: 200,
            availableSpots: 87,
            pricePerHour: 1.0,
            openingHours: '9:00 - 21:00',
            features: ['Centre commercial', 'Sécurisé', 'Gratuit 1ère heure'],
          ),
          ParkingSpot(
            id: 'gammarth_2',
            name: 'Parking Plage Gammarth',
            zoneId: 'gammarth',
            zoneName: 'Gammarth / Ghazala',
            location: const LatLng(36.9150, 10.3100),
            totalSpots: 150,
            availableSpots: 65,
            pricePerHour: 1.0,
            isOpen24h: true,
            features: ['Près de la plage', 'Hôtels à proximité', 'Éclairé'],
          ),
          ParkingSpot(
            id: 'gammarth_3',
            name: 'Parking Marina Gammarth',
            zoneId: 'gammarth',
            zoneName: 'Gammarth / Ghazala',
            location: const LatLng(36.9165, 10.3085),
            totalSpots: 100,
            availableSpots: 0,
            pricePerHour: 1.0,
            openingHours: '8:00 - 23:00',
            features: ['Marina', 'Restaurants', 'VIP'],
          ),
        ],
      ),

      // Carthage
      ParkingZone(
        id: 'carthage',
        name: 'Carthage',
        centerLocation: const LatLng(36.8529, 10.3233),
        parkings: [
          ParkingSpot(
            id: 'carthage_1',
            name: 'Parking Site Archéologique',
            zoneId: 'carthage',
            zoneName: 'Carthage',
            location: const LatLng(36.8529, 10.3233),
            totalSpots: 70,
            availableSpots: 22,
            pricePerHour: 1.0,
            openingHours: '8:00 - 18:00',
            features: ['Site historique', 'Guidé'],
          ),
          ParkingSpot(
            id: 'carthage_2',
            name: 'Parking Hannibal',
            zoneId: 'carthage',
            zoneName: 'Carthage',
            location: const LatLng(36.8545, 10.3210),
            totalSpots: 50,
            availableSpots: 18,
            pricePerHour: 1.0,
            openingHours: '7:00 - 20:00',
            features: ['Résidentiel', 'Sécurisé'],
          ),
        ],
      ),

      // Sidi Bou Said
      ParkingZone(
        id: 'sidi_bou_said',
        name: 'Sidi Bou Saïd',
        centerLocation: const LatLng(36.8687, 10.3412),
        parkings: [
          ParkingSpot(
            id: 'sbs_1',
            name: 'Parking Principal Sidi Bou Saïd',
            zoneId: 'sidi_bou_said',
            zoneName: 'Sidi Bou Saïd',
            location: const LatLng(36.8687, 10.3412),
            totalSpots: 90,
            availableSpots: 5,
            pricePerHour: 1.0,
            openingHours: '8:00 - 22:00',
            features: ['Touristique', 'Navette disponible'],
          ),
          ParkingSpot(
            id: 'sbs_2',
            name: 'Parking Café des Délices',
            zoneId: 'sidi_bou_said',
            zoneName: 'Sidi Bou Saïd',
            location: const LatLng(36.8705, 10.3425),
            totalSpots: 40,
            availableSpots: 0,
            pricePerHour: 1.0,
            openingHours: '9:00 - 21:00',
            features: ['Vue panoramique', 'Café'],
          ),
        ],
      ),

      // Centre Ville Tunis
      ParkingZone(
        id: 'centre_tunis',
        name: 'Centre Ville Tunis',
        centerLocation: const LatLng(36.8065, 10.1815),
        parkings: [
          ParkingSpot(
            id: 'tunis_1',
            name: 'Parking Avenue Habib Bourguiba',
            zoneId: 'centre_tunis',
            zoneName: 'Centre Ville Tunis',
            location: const LatLng(36.8065, 10.1815),
            totalSpots: 150,
            availableSpots: 42,
            pricePerHour: 1.0,
            isOpen24h: true,
            features: ['Centre-ville', 'Métro à proximité', 'Sécurisé'],
          ),
          ParkingSpot(
            id: 'tunis_2',
            name: 'Parking Lafayette',
            zoneId: 'centre_tunis',
            zoneName: 'Centre Ville Tunis',
            location: const LatLng(36.8085, 10.1825),
            totalSpots: 180,
            availableSpots: 95,
            pricePerHour: 1.0,
            openingHours: '6:00 - 23:00',
            features: ['Shopping', 'Cinéma', 'Restaurants'],
          ),
          ParkingSpot(
            id: 'tunis_3',
            name: 'Parking Medina',
            zoneId: 'centre_tunis',
            zoneName: 'Centre Ville Tunis',
            location: const LatLng(36.8045, 10.1795),
            totalSpots: 100,
            availableSpots: 15,
            pricePerHour: 1.0,
            openingHours: '8:00 - 20:00',
            features: ['Médina', 'Souks', 'Historique'],
          ),
        ],
      ),

      // Les Berges du Lac
      ParkingZone(
        id: 'berges_lac',
        name: 'Les Berges du Lac',
        centerLocation: const LatLng(36.8372, 10.2425),
        parkings: [
          ParkingSpot(
            id: 'lac_1',
            name: 'Parking Mall of Tunisia',
            zoneId: 'berges_lac',
            zoneName: 'Les Berges du Lac',
            location: const LatLng(36.8372, 10.2425),
            totalSpots: 500,
            availableSpots: 234,
            pricePerHour: 1.0,
            isOpen24h: true,
            features: ['Centre commercial', 'Gratuit 2 premières heures', 'Couvert'],
          ),
          ParkingSpot(
            id: 'lac_2',
            name: 'Parking Tunisia Mall',
            zoneId: 'berges_lac',
            zoneName: 'Les Berges du Lac',
            location: const LatLng(36.8350, 10.2410),
            totalSpots: 400,
            availableSpots: 156,
            pricePerHour: 1.0,
            openingHours: '9:00 - 22:00',
            features: ['Shopping', 'Cinéma', 'Restaurants'],
          ),
          ParkingSpot(
            id: 'lac_3',
            name: 'Parking Lac 2',
            zoneId: 'berges_lac',
            zoneName: 'Les Berges du Lac',
            location: const LatLng(36.8390, 10.2445),
            totalSpots: 120,
            availableSpots: 67,
            pricePerHour: 1.0,
            isOpen24h: true,
            features: ['Bureaux', 'Résidentiel', 'Sécurisé'],
          ),
        ],
      ),
    ];
  }

  static List<ParkingSpot> getAllParkings() {
    return getAllZones().expand((zone) => zone.parkings).toList();
  }

  static ParkingZone? getZoneById(String id) {
    try {
      return getAllZones().firstWhere((zone) => zone.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<ParkingSpot> getParkingsByZone(String zoneId) {
    return getAllParkings().where((p) => p.zoneId == zoneId).toList();
  }
}

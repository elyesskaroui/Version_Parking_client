import 'package:flutter/foundation.dart';
import '../models/towing_record.dart';

// 🔧 Service de gestion des remorquages (STOCKAGE LOCAL - PAS DE FIREBASE)
class TowingService extends ChangeNotifier {
  // 🌐 INSTANCE GLOBALE PARTAGÉE (Singleton)
  static final TowingService _instance = TowingService._internal();
  factory TowingService() => _instance;
  TowingService._internal();

  // Stockage local en mémoire
  final List<TowingRecord> _towingRecords = [];
  final List<StorageLocation> _storageLocations = [
    StorageLocation(
      id: 'depot_1',
      name: 'Dépôt Principal - Zone A',
      address: 'Avenue Mohammed V, Tunis',
      totalSlots: 50,
      availableSlots: 50,
      occupiedSlots: [],
    ),
    StorageLocation(
      id: 'depot_2',
      name: 'Dépôt Secondaire - Zone B',
      address: 'Rue de la République, La Marsa',
      totalSlots: 30,
      availableSlots: 30,
      occupiedSlots: [],
    ),
  ];

  List<TowingRecord> get towingRecords => List.unmodifiable(_towingRecords);
  List<StorageLocation> get storageLocations => List.unmodifiable(_storageLocations);

  // 🚗 Enregistrer un nouveau remorquage
  Future<TowingRecord> createTowingRecord({
    required String plateNumber,
    required String countryCode,
    required String vehicleModel,
    required String vehicleColor,
    required String reason,
    required String towingLocation,
    required double unpaidAmount,
    required String agentId,
    required String agentName,
    List<String> photoUrls = const [],
    String notes = '',
  }) async {
    // Attribution automatique d'un emplacement
    final storage = await _assignStorageSlot();

    final record = TowingRecord(
      id: 'TOW-${DateTime.now().millisecondsSinceEpoch}',
      plateNumber: plateNumber,
      countryCode: countryCode,
      vehicleModel: vehicleModel,
      vehicleColor: vehicleColor,
      reason: reason,
      towingDate: DateTime.now(),
      towingLocation: towingLocation,
      storageLocation: storage['location'] ?? '',
      storageSlot: storage['slot'] ?? '',
      unpaidAmount: unpaidAmount,
      agentId: agentId,
      agentName: agentName,
      status: TowingStatus.towed,
      photoUrls: photoUrls,
      notes: notes,
    );

    // Ajouter au stockage local
    _towingRecords.add(record);
    notifyListeners();

    debugPrint('✅ Remorquage ${record.id} enregistré localement');

    return record;
  }

  // 🎯 Attribution automatique d'emplacement
  Future<Map<String, String>> _assignStorageSlot() async {
    // Trouver le dépôt avec de la place
    for (var location in _storageLocations) {
      if (location.availableSlots > 0) {
        // Générer un numéro de slot
        final slotNumber = location.totalSlots - location.availableSlots + 1;
        final slotId = '${location.id.toUpperCase()}-${slotNumber.toString().padLeft(3, '0')}';

        // Mettre à jour la disponibilité
        location.occupiedSlots.add(slotId);
        
        return {
          'location': location.name,
          'slot': slotId,
          'address': location.address,
        };
      }
    }

    throw Exception('Aucun emplacement disponible');
  }

  // 🔍 Rechercher par immatriculation
  Future<List<TowingRecord>> searchByPlateNumber(String plateNumber) async {
    await Future.delayed(Duration(milliseconds: 300)); // Simulation recherche
    return _towingRecords
        .where((record) => record.plateNumber.toUpperCase().contains(plateNumber.toUpperCase()))
        .toList();
  }

  // 📊 Obtenir tous les enregistrements actifs
  List<TowingRecord> getActiveTowings() {
    return _towingRecords
        .where((record) => record.status != TowingStatus.released)
        .toList();
  }

  // 📈 Statistiques
  Map<String, dynamic> getStatistics() {
    final total = _towingRecords.length;
    final active = getActiveTowings().length;
    final released = _towingRecords.where((r) => r.status == TowingStatus.released).length;
    final totalRevenue = _towingRecords
        .where((r) => r.status == TowingStatus.released)
        .fold(0.0, (sum, record) => sum + record.unpaidAmount);

    return {
      'total': total,
      'active': active,
      'released': released,
      'revenue': totalRevenue,
    };
  }

  // ✅ Libérer un véhicule
  Future<void> releaseVehicle({
    required String recordId,
    required String releaseAgentId,
    required String paymentId,
  }) async {
    final index = _towingRecords.indexWhere((r) => r.id == recordId);
    if (index != -1) {
      final record = _towingRecords[index];
      _towingRecords[index] = record.copyWith(
        status: TowingStatus.released,
        releaseDate: DateTime.now().toIso8601String(),
        releaseAgentId: releaseAgentId,
        paymentId: paymentId,
      );

      // Libérer l'emplacement
      _freeStorageSlot(record.storageSlot);

      notifyListeners();
      
      debugPrint('✅ Véhicule ${record.plateNumber} libéré');
    }
  }

  // 🔓 Libérer un emplacement
  void _freeStorageSlot(String slotId) {
    for (var location in _storageLocations) {
      if (location.occupiedSlots.contains(slotId)) {
        location.occupiedSlots.remove(slotId);
        break;
      }
    }
  }

  // ✏️ Modifier le numéro de matricule d'un véhicule
  Future<bool> updatePlateNumber({
    required String recordId,
    required String newPlateNumber,
    required String newCountryCode,
  }) async {
    final index = _towingRecords.indexWhere((r) => r.id == recordId);
    if (index != -1) {
      final record = _towingRecords[index];
      _towingRecords[index] = record.copyWith(
        plateNumber: newPlateNumber,
        countryCode: newCountryCode,
      );

      notifyListeners();
      
      debugPrint('✅ Matricule modifié: ${record.plateNumber} → $newPlateNumber');
      return true;
    }
    return false;
  }
}

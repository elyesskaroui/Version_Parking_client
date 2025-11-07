// 🚗 Modèle de données pour les enregistrements de remorquage
class TowingRecord {
  final String id;
  final String plateNumber;
  final String countryCode;
  final String vehicleModel;
  final String vehicleColor;
  final String reason;
  final DateTime towingDate;
  final String towingLocation;
  final String storageLocation;
  final String storageSlot;
  final double unpaidAmount;
  final String agentId;
  final String agentName;
  final TowingStatus status;
  final String? releaseDate;
  final String? releaseAgentId;
  final String? paymentId;
  final List<String> photoUrls;
  final String notes;

  TowingRecord({
    required this.id,
    required this.plateNumber,
    required this.countryCode,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.reason,
    required this.towingDate,
    required this.towingLocation,
    required this.storageLocation,
    required this.storageSlot,
    required this.unpaidAmount,
    required this.agentId,
    required this.agentName,
    required this.status,
    this.releaseDate,
    this.releaseAgentId,
    this.paymentId,
    this.photoUrls = const [],
    this.notes = '',
  });

  // Getter pour le drapeau basé sur le code pays
  String get countryFlag {
    final flags = {
      'TN': '🇹🇳', 'FR': '🇫🇷', 'DE': '🇩🇪', 'IT': '🇮🇹', 'ES': '🇪🇸',
      'GB': '🇬🇧', 'US': '🇺🇸', 'CA': '🇨🇦', 'MA': '🇲🇦', 'DZ': '🇩🇿',
      'SA': '🇸🇦', 'AE': '🇦🇪', 'EG': '🇪🇬', 'LY': '🇱🇾', 'TR': '🇹🇷',
      'JP': '🇯🇵', 'CN': '🇨🇳', 'BE': '🇧🇪', 'CH': '🇨🇭', 'NL': '🇳🇱',
      'AT': '🇦🇹', 'SE': '🇸🇪', 'LR': '🇱🇷', 'NO': '🇳🇴', 'DK': '🇩🇰',
      'PL': '🇵🇱', 'PT': '🇵🇹', 'GR': '🇬🇷', 'IE': '🇮🇪', 'FI': '🇫🇮',
      'BR': '🇧🇷', 'MX': '🇲🇽', 'AU': '🇦🇺',
    };
    return flags[countryCode] ?? '🏳️';
  }

  // Conversion vers Map pour Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plateNumber': plateNumber,
      'countryCode': countryCode,
      'vehicleModel': vehicleModel,
      'vehicleColor': vehicleColor,
      'reason': reason,
      'towingDate': towingDate.toIso8601String(),
      'towingLocation': towingLocation,
      'storageLocation': storageLocation,
      'storageSlot': storageSlot,
      'unpaidAmount': unpaidAmount,
      'agentId': agentId,
      'agentName': agentName,
      'status': status.toString(),
      'releaseDate': releaseDate,
      'releaseAgentId': releaseAgentId,
      'paymentId': paymentId,
      'photoUrls': photoUrls,
      'notes': notes,
    };
  }

  // Création depuis Map (Firebase)
  factory TowingRecord.fromMap(Map<String, dynamic> map) {
    return TowingRecord(
      id: map['id'] ?? '',
      plateNumber: map['plateNumber'] ?? '',
      countryCode: map['countryCode'] ?? '',
      vehicleModel: map['vehicleModel'] ?? '',
      vehicleColor: map['vehicleColor'] ?? '',
      reason: map['reason'] ?? '',
      towingDate: DateTime.parse(map['towingDate']),
      towingLocation: map['towingLocation'] ?? '',
      storageLocation: map['storageLocation'] ?? '',
      storageSlot: map['storageSlot'] ?? '',
      unpaidAmount: (map['unpaidAmount'] ?? 0).toDouble(),
      agentId: map['agentId'] ?? '',
      agentName: map['agentName'] ?? '',
      status: TowingStatus.values.firstWhere(
        (e) => e.toString() == map['status'],
        orElse: () => TowingStatus.towed,
      ),
      releaseDate: map['releaseDate'],
      releaseAgentId: map['releaseAgentId'],
      paymentId: map['paymentId'],
      photoUrls: List<String>.from(map['photoUrls'] ?? []),
      notes: map['notes'] ?? '',
    );
  }

  TowingRecord copyWith({
    String? id,
    String? plateNumber,
    String? countryCode,
    String? vehicleModel,
    String? vehicleColor,
    String? reason,
    DateTime? towingDate,
    String? towingLocation,
    String? storageLocation,
    String? storageSlot,
    double? unpaidAmount,
    String? agentId,
    String? agentName,
    TowingStatus? status,
    String? releaseDate,
    String? releaseAgentId,
    String? paymentId,
    List<String>? photoUrls,
    String? notes,
  }) {
    return TowingRecord(
      id: id ?? this.id,
      plateNumber: plateNumber ?? this.plateNumber,
      countryCode: countryCode ?? this.countryCode,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      reason: reason ?? this.reason,
      towingDate: towingDate ?? this.towingDate,
      towingLocation: towingLocation ?? this.towingLocation,
      storageLocation: storageLocation ?? this.storageLocation,
      storageSlot: storageSlot ?? this.storageSlot,
      unpaidAmount: unpaidAmount ?? this.unpaidAmount,
      agentId: agentId ?? this.agentId,
      agentName: agentName ?? this.agentName,
      status: status ?? this.status,
      releaseDate: releaseDate ?? this.releaseDate,
      releaseAgentId: releaseAgentId ?? this.releaseAgentId,
      paymentId: paymentId ?? this.paymentId,
      photoUrls: photoUrls ?? this.photoUrls,
      notes: notes ?? this.notes,
    );
  }
}

// 📊 Statuts possibles du remorquage
enum TowingStatus {
  towed,        // Véhicule remorqué, en attente
  stored,       // Stocké dans le dépôt
  released,     // Libéré après paiement
  cancelled,    // Annulé (erreur)
}

// 🎯 Motifs de remorquage
class TowingReason {
  static const String unpaidParking = 'Stationnement impayé';
  static const String expiredTime = 'Temps expiré non payé';
  static const String illegalParking = 'Stationnement illégal';
  static const String noPermit = 'Sans autorisation';
  static const String blockingAccess = 'Obstruction d\'accès';
  static const String other = 'Autre';

  static List<String> getAllReasons() {
    return [
      unpaidParking,
      expiredTime,
      illegalParking,
      noPermit,
      blockingAccess,
      other,
    ];
  }
}

// 📍 Emplacements de stockage
class StorageLocation {
  final String id;
  final String name;
  final String address;
  final int totalSlots;
  final int availableSlots;
  final List<String> occupiedSlots;

  StorageLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.totalSlots,
    required this.availableSlots,
    required this.occupiedSlots,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'totalSlots': totalSlots,
      'availableSlots': availableSlots,
      'occupiedSlots': occupiedSlots,
    };
  }

  factory StorageLocation.fromMap(Map<String, dynamic> map) {
    return StorageLocation(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      totalSlots: map['totalSlots'] ?? 0,
      availableSlots: map['availableSlots'] ?? 0,
      occupiedSlots: List<String>.from(map['occupiedSlots'] ?? []),
    );
  }
}

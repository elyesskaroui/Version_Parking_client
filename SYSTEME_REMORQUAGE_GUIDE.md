# 🚚 Système de Gestion de Remorquage Professionnel

## 📋 Vue d'Ensemble

Système complet de gestion des véhicules remorqués avec trois interfaces principales :
- **Interface Agent** : Pour l'enregistrement des remorquages sur le terrain
- **Interface Utilisateur** : Pour la vérification du statut de remorquage
- **Tableau de Bord** : Pour la supervision et les statistiques

---

## 🏗️ Architecture

### Structure des Fichiers

```
lib/
├── models/
│   └── towing_record.dart          # Modèles de données
├── services/
│   └── towing_service.dart         # Logique métier
├── screens/
│   ├── agent_towing_screen.dart    # Interface agent
│   ├── user_towing_status_screen.dart  # Interface utilisateur
│   └── towing_dashboard_screen.dart    # Tableau de bord admin
└── towing_integration_example.dart  # Guide d'intégration
```

### Modèles de Données

#### TowingRecord
Enregistrement complet d'un remorquage :
- ID unique
- Informations véhicule (plaque, pays, modèle, couleur)
- Détails remorquage (motif, date, lieu)
- Emplacement stockage (dépôt, slot)
- Montant impayé
- Informations agent
- Statut (En Transit, En Dépôt, Libéré, Annulé)
- Photos et notes

#### TowingStatus (Enum)
- `towed` : Véhicule en cours de transport
- `stored` : Véhicule au dépôt
- `released` : Véhicule libéré
- `cancelled` : Remorquage annulé

#### TowingReason
Motifs prédéfinis :
- Stationnement non payé
- Stationnement interdit
- Abandon de véhicule
- Blocage de circulation
- Véhicule en panne
- Autre raison

#### StorageLocation
Gestion des emplacements de stockage :
- ID du dépôt
- Nom du dépôt
- Nombre total de places
- Places occupées
- Liste des emplacements disponibles

---

## 🎨 Interfaces Utilisateur

### 1. Interface Agent (`agent_towing_screen.dart`)

**Fonctionnalités :**
- ✅ Sélection du pays avec drapeau
- ✅ Saisie du numéro d'immatriculation
- ✅ Informations du véhicule (modèle, couleur)
- ✅ Sélection du motif de remorquage
- ✅ Lieu de remorquage
- ✅ Montant impayé
- ✅ Notes additionnelles
- ✅ Attribution automatique d'emplacement
- ✅ Confirmation avec détails de l'emplacement

**Navigation :**
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => AgentTowingScreen(
      agentId: 'AGENT_001',
      agentName: 'Ahmed Benali',
    ),
  ),
);
```

**Capture d'écran conceptuelle :**
```
┌─────────────────────────────────┐
│  🚗 Enregistrement Remorquage   │
│  Agent: Ahmed Benali            │
├─────────────────────────────────┤
│                                 │
│  🚗 Informations du Véhicule    │
│  ┌───────┬──────────────────┐   │
│  │ 🇹🇳 ▼ │ AA-123-BB        │   │
│  └───────┴──────────────────┘   │
│  Modèle: Toyota Corolla         │
│  Couleur: [Blanc] [Noir] ...    │
│                                 │
│  📋 Détails du Remorquage       │
│  Motif: Stationnement non payé  │
│  Lieu: Avenue Habib Bourguiba   │
│  Montant: 150.00 AED            │
│  Notes: ...                     │
│                                 │
│  [ENREGISTRER LE REMORQUAGE]    │
└─────────────────────────────────┘
```

---

### 2. Interface Utilisateur (`user_towing_status_screen.dart`)

**Fonctionnalités :**
- 🔍 Recherche par numéro d'immatriculation
- 📋 Affichage complet des informations
- 📍 Localisation du dépôt
- 💰 Montant à payer
- 💳 Bouton de paiement (à intégrer)
- 📱 Interface responsive

**Navigation :**
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => UserTowingStatusScreen(),
  ),
);
```

**Flux Utilisateur :**
1. Saisie du numéro de plaque
2. Clic sur "RECHERCHER"
3. Affichage des résultats (si trouvé)
4. Consultation des détails
5. Option de paiement

**États possibles :**
- ✅ Aucun remorquage trouvé (véhicule OK)
- ⚠️ En Transit
- 🚨 En Dépôt (action requise)
- ✓ Libéré

---

### 3. Tableau de Bord Admin (`towing_dashboard_screen.dart`)

**Fonctionnalités :**
- 📊 Statistiques en temps réel
  - Total des remorquages
  - Remorquages actifs
  - Véhicules libérés
  - Revenus générés
- 📋 Liste des remorquages actifs
- 🔍 Détails complets par véhicule
- ✅ Libération de véhicule
- 🔄 Rafraîchissement automatique

**Navigation :**
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => TowingDashboardScreen(),
  ),
);
```

**Métriques affichées :**
```
┌──────────────┬──────────────┐
│  Total       │  Actifs      │
│  248         │  12          │
└──────────────┴──────────────┘
┌──────────────┬──────────────┐
│  Libérés     │  Revenus     │
│  236         │  35,400 AED  │
└──────────────┴──────────────┘

Remorquages Actifs:
┌─────────────────────────────┐
│ 🇹🇳 AA-123-BB  [En Dépôt]   │
│ Toyota Corolla              │
│ 📅 15/01/2024  📍 A-12      │
│ 💰 150.00 AED               │
└─────────────────────────────┘
```

---

## 🔧 Service Layer (`towing_service.dart`)

### Méthodes Principales

#### `createTowingRecord()`
Crée un nouvel enregistrement de remorquage avec attribution automatique d'emplacement.

**Paramètres :**
```dart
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
  String notes = '',
})
```

**Retour :** `TowingRecord` avec ID et emplacement assigné

---

#### `searchByPlateNumber()`
Recherche tous les remorquages pour un numéro de plaque.

**Paramètres :**
```dart
List<TowingRecord> searchByPlateNumber(String plateNumber)
```

**Retour :** Liste de `TowingRecord` correspondants

---

#### `releaseVehicle()`
Libère un véhicule après paiement.

**Paramètres :**
```dart
Future<void> releaseVehicle({
  required String recordId,
  required String releaseAgentId,
  required String paymentId,
})
```

**Actions :**
- Met à jour le statut à `released`
- Enregistre la date de libération
- Libère l'emplacement de stockage
- Notifie les listeners

---

#### `getStatistics()`
Calcule les statistiques globales.

**Retour :**
```dart
{
  'total': 248,        // Total de remorquages
  'active': 12,        // Remorquages actifs
  'released': 236,     // Véhicules libérés
  'revenue': 35400.0,  // Revenus totaux (AED)
}
```

---

## 🚀 Guide d'Intégration

### Étape 1 : Import des Dépendances

Assurez-vous que `pubspec.yaml` contient :
```yaml
dependencies:
  flutter:
    sdk: flutter
  intl: ^0.18.0  # Pour le formatage des dates
```

### Étape 2 : Import dans votre App

Dans `main.dart` :
```dart
import 'towing_integration_example.dart';

// Option 1: Navigation directe
ElevatedButton(
  child: Text('Système de Remorquage'),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TowingSystemDemo(),
      ),
    );
  },
)

// Option 2: Routes nommées
MaterialApp(
  routes: {
    '/towing': (context) => TowingSystemDemo(),
    '/agent-towing': (context) => AgentTowingScreen(
      agentId: currentUser.id,
      agentName: currentUser.name,
    ),
    '/check-towing': (context) => UserTowingStatusScreen(),
    '/towing-dashboard': (context) => TowingDashboardScreen(),
  },
)
```

### Étape 3 : Gestion des Rôles

Contrôle d'accès basé sur les rôles :
```dart
void navigateToTowingSystem(BuildContext context, User user) {
  if (user.role == 'agent') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgentTowingScreen(
          agentId: user.id,
          agentName: user.fullName,
        ),
      ),
    );
  } else if (user.role == 'admin') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TowingDashboardScreen(),
      ),
    );
  } else {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserTowingStatusScreen(),
      ),
    );
  }
}
```

---

## 🔥 Intégration Firebase (À Implémenter)

### Configuration

1. Ajoutez Firebase à votre projet :
```yaml
dependencies:
  firebase_core: ^2.24.0
  cloud_firestore: ^4.13.0
```

2. Initialisez Firebase dans `main.dart` :
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}
```

### Structure Firestore

```
towing_records/
  ├── {recordId}/
  │   ├── id: "TOW_20240115_001"
  │   ├── plateNumber: "AA-123-BB"
  │   ├── countryCode: "TN"
  │   ├── vehicleModel: "Toyota Corolla"
  │   ├── vehicleColor: "Blanc"
  │   ├── reason: "Stationnement non payé"
  │   ├── towingDate: Timestamp
  │   ├── towingLocation: "Avenue Habib Bourguiba"
  │   ├── storageLocation: "Dépôt Central Tunis"
  │   ├── storageSlot: "A-12"
  │   ├── unpaidAmount: 150.0
  │   ├── agentId: "AGENT_001"
  │   ├── agentName: "Ahmed Benali"
  │   ├── status: "stored"
  │   ├── releaseDate: null
  │   ├── releaseAgentId: null
  │   ├── paymentId: null
  │   ├── photoUrls: []
  │   └── notes: ""

storage_locations/
  ├── {locationId}/
  │   ├── id: "DEPOT_01"
  │   ├── name: "Dépôt Central Tunis"
  │   ├── totalCapacity: 100
  │   ├── occupiedSlots: 12
  │   └── availableSlots: ["A-1", "A-2", ...]
```

### Méthodes Firebase à Implémenter

Dans `towing_service.dart`, remplacez les méthodes placeholder :

```dart
// Sauvegarder un nouveau remorquage
Future<void> _saveToFirebase(TowingRecord record) async {
  await FirebaseFirestore.instance
      .collection('towing_records')
      .doc(record.id)
      .set(record.toMap());
}

// Mettre à jour un remorquage
Future<void> _updateFirebase(TowingRecord record) async {
  await FirebaseFirestore.instance
      .collection('towing_records')
      .doc(record.id)
      .update(record.toMap());
}

// Charger depuis Firebase
Future<void> loadFromFirebase() async {
  final snapshot = await FirebaseFirestore.instance
      .collection('towing_records')
      .get();
  
  _towingRecords = snapshot.docs
      .map((doc) => TowingRecord.fromMap(doc.data()))
      .toList();
  
  notifyListeners();
}

// Écouter les changements en temps réel
void listenToFirebase() {
  FirebaseFirestore.instance
      .collection('towing_records')
      .snapshots()
      .listen((snapshot) {
    _towingRecords = snapshot.docs
        .map((doc) => TowingRecord.fromMap(doc.data()))
        .toList();
    notifyListeners();
  });
}
```

---

## 📱 Fonctionnalités Avancées (Futures Améliorations)

### 1. Notifications Push
- ✉️ Alerter l'utilisateur quand son véhicule est remorqué
- 📢 Notifier l'agent lors d'une nouvelle assignation
- ✅ Confirmer la libération du véhicule

### 2. Géolocalisation
- 📍 Carte interactive des dépôts
- 🚗 Traçage GPS du remorquage en temps réel
- 🗺️ Navigation vers le dépôt

### 3. Paiement en Ligne
- 💳 Intégration Stripe/PayPal
- 📱 Paiement mobile (Apple Pay, Google Pay)
- 🧾 Génération de reçus PDF

### 4. Photos
- 📸 Upload de photos du véhicule
- 🖼️ Galerie de preuves
- ☁️ Stockage Firebase Storage

### 5. Rapports
- 📊 Rapports mensuels automatiques
- 📈 Graphiques de performance
- 📄 Export PDF/Excel

### 6. Multi-langue
- 🌍 Support Arabe, Français, Anglais
- 🔤 Traduction automatique

---

## 🎯 Cas d'Utilisation

### Scénario 1 : Agent Remorque un Véhicule
1. Agent ouvre l'app sur le terrain
2. Sélectionne "Interface Agent"
3. Scanne ou saisit la plaque
4. Sélectionne le pays (🇹🇳 Tunisia)
5. Remplit les informations
6. Sélectionne le motif
7. Prend des photos (optionnel)
8. Enregistre → Emplacement automatique assigné
9. Confirmation affichée avec l'emplacement

### Scénario 2 : Propriétaire Cherche son Véhicule
1. Ouvre l'app ou le site web public
2. Sélectionne "Vérifier Statut"
3. Saisit son numéro de plaque
4. Clique "RECHERCHER"
5. Voit le statut : "En Dépôt"
6. Consulte les détails (lieu, montant)
7. Clique "PAYER ET RÉCUPÉRER"
8. Procède au paiement
9. Reçoit confirmation de libération

### Scénario 3 : Admin Supervise les Opérations
1. Connexion à l'interface admin
2. Consulte le tableau de bord
3. Voit les statistiques :
   - 12 remorquages actifs
   - 236 libérés ce mois
   - 35,400 AED de revenus
4. Clique sur un remorquage actif
5. Vérifie les détails
6. Libère manuellement si nécessaire

---

## 🛠️ Personnalisation

### Thème de Couleur
Modifiez les couleurs dans chaque écran :
```dart
// Couleur principale
Colors.orange → Colors.blue

// Couleur de statut
Colors.red → Colors.purple
```

### Pays Supportés
Ajoutez des pays dans `agent_towing_screen.dart` :
```dart
final List<Map<String, String>> countries = [
  {'code': 'TN', 'name': 'Tunisia', 'flag': '🇹🇳'},
  {'code': 'FR', 'name': 'France', 'flag': '🇫🇷'},
  // Ajoutez vos pays ici
  {'code': 'XX', 'name': 'Votre Pays', 'flag': '🏳️'},
];
```

### Motifs de Remorquage
Modifiez dans `models/towing_record.dart` :
```dart
class TowingReason {
  static const String unpaidParking = 'Stationnement non payé';
  static const String illegalParking = 'Stationnement interdit';
  // Ajoutez vos motifs ici
  static const String yourReason = 'Votre motif personnalisé';
  
  static List<String> getAllReasons() {
    return [
      unpaidParking,
      illegalParking,
      yourReason, // Ajoutez-le ici
    ];
  }
}
```

---

## 📞 Support

Pour toute question ou assistance :
- 📧 Email : support@towingsystem.com
- 📱 Téléphone : +216 XX XXX XXX
- 🌐 Documentation : [docs.towingsystem.com]

---

## 📄 Licence

© 2024 Système de Gestion de Remorquage. Tous droits réservés.

---

**Développé avec ❤️ et Flutter**

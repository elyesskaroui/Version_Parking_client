# 🔥 Guide de Configuration Firebase pour le Système de Remorquage

## 📋 Statut Actuel
✅ Code Firebase intégré  
✅ Dépendances installées  
⚠️ Configuration Firebase requise pour fonctionnement complet

## 🚀 Étapes de Configuration

### Étape 1 : Créer un Projet Firebase
1. Allez sur https://console.firebase.google.com/
2. Cliquez sur **"Ajouter un projet"**
3. Nom du projet : **parking-towing-app** (ou votre choix)
4. Acceptez les conditions
5. **Désactivez Google Analytics** (optionnel pour commencer)
6. Cliquez sur **"Créer le projet"**

### Étape 2 : Ajouter une Application Android
1. Dans la console Firebase, cliquez sur l'icône **Android**
2. **Nom du package** : `com.example.flutter_application_1`  
   (trouvé dans `android/app/build.gradle`)
3. **Surnom de l'application** : Parking Towing App
4. Laissez SHA-1 vide pour l'instant
5. Cliquez sur **"Enregistrer l'application"**

### Étape 3 : Télécharger google-services.json
1. Firebase vous donne un fichier **google-services.json**
2. Téléchargez-le
3. Placez-le dans : `android/app/google-services.json`

### Étape 4 : Activer Firestore
1. Dans la console Firebase, allez dans **Firestore Database**
2. Cliquez sur **"Créer une base de données"**
3. Choisissez **"Commencer en mode test"** (temporaire)
4. Sélectionnez une région : **europe-west** (proche de la Tunisie)
5. Cliquez sur **"Activer"**

### Étape 5 : Configurer les Règles de Sécurité
Dans l'onglet **Règles** de Firestore, collez :

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Collection des remorquages
    match /towings/{towingId} {
      // Lecture : tout le monde (pour vérifier statut)
      allow read: if true;
      
      // Écriture : authentifié uniquement (agents)
      // Pour l'instant, on autorise tout en mode développement
      allow write: if true;
    }
  }
}
```

**⚠️ IMPORTANT** : Ces règles sont pour le développement. En production, ajoutez l'authentification !

### Étape 6 : Utiliser FlutterFire CLI (RECOMMANDÉ)
C'est la méthode automatique !

```bash
# Installer FlutterFire CLI
dart pub global activate flutterfire_cli

# Configurer Firebase automatiquement
flutterfire configure
```

Suivez les instructions :
- Sélectionnez votre projet Firebase
- Sélectionnez les plateformes (Android, iOS, Web)
- Cela va générer automatiquement `firebase_options.dart` avec les bonnes clés !

### Étape 7 : Tester la Connexion
Après configuration, lancez l'app :

```bash
flutter run
```

Vous devriez voir dans la console :
```
✅ Firebase initialisé avec succès
✅ 0 remorquages chargés depuis Firebase
```

---

## 🧪 Test du Système

### Test 1 : Enregistrer un véhicule
1. Ouvrez l'app
2. Bouton orange → **Interface Agent**
3. Remplissez le formulaire
4. Cliquez **"Enregistrer"**
5. ✅ Vérifiez dans **Firebase Console → Firestore Database**
6. Vous devriez voir une nouvelle entrée dans la collection `towings` !

### Test 2 : Vérifier la persistence
1. **Fermez complètement l'application**
2. Relancez l'app
3. Allez dans **Tableau de Bord**
4. ✅ Les statistiques devraient afficher les données sauvegardées !
5. ✅ La liste des remorquages devrait être présente !

### Test 3 : Recherche
1. Allez dans **Vérifier Statut**
2. Entrez la plaque du véhicule enregistré
3. ✅ Le message rouge "REMORQUAGE TROUVÉ" devrait apparaître
4. ✅ Les données proviennent de Firebase !

---

## 📊 Structure de la Base de Données

### Collection : `towings`

```
towings/
  └── TOW-1699876543210/
      ├── id: "TOW-1699876543210"
      ├── plateNumber: "123 TU 1234"
      ├── countryCode: "TN"
      ├── vehicleModel: "Toyota Corolla"
      ├── vehicleColor: "Bleue"
      ├── reason: "Stationnement interdit"
      ├── towingDate: "2025-11-07T10:30:00.000Z"
      ├── towingLocation: "Avenue Habib Bourguiba"
      ├── storageLocation: "Dépôt Principal - Zone A"
      ├── storageSlot: "DEPOT_1-001"
      ├── unpaidAmount: 150.0
      ├── agentId: "AGENT001"
      ├── agentName: "Agent de Terrain"
      ├── status: "towed"
      ├── photoUrls: []
      └── notes: ""
```

---

## 🔧 Fonctionnalités Firebase Implémentées

### ✅ Déjà Implémenté
- ✅ **Sauvegarde automatique** : Quand l'agent enregistre → Firebase
- ✅ **Chargement au démarrage** : Les données sont restaurées
- ✅ **Mise à jour statut** : Quand véhicule libéré → Firebase mis à jour
- ✅ **Recherche en temps réel** : Recherche dans Firestore
- ✅ **Statistiques dynamiques** : Calculées depuis Firebase

### 🔄 Mode Hybride
L'app fonctionne en **mode hybride** :
- **Avec Firebase** : Données persistantes, synchronisées
- **Sans Firebase** : Mode local, données temporaires (perdues au redémarrage)

---

## ⚠️ Résolution des Problèmes

### Erreur : "Firebase not initialized"
**Solution** : Vérifiez que `google-services.json` est bien placé dans `android/app/`

### Erreur : "Permission denied"
**Solution** : Vérifiez les règles Firestore (voir Étape 5)

### Données ne se sauvegardent pas
1. Vérifiez la console Firebase → logs d'erreurs
2. Vérifiez la connexion Internet
3. Regardez les logs Flutter : `flutter logs`

### L'app plante au démarrage
**Solution temporaire** : Commentez l'initialisation Firebase dans `main.dart` :

```dart
// Temporaire : désactiver Firebase
// await Firebase.initializeApp(...);
```

---

## 🎯 Prochaines Étapes (Optionnel)

### 1. Authentification
Ajouter Firebase Auth pour sécuriser les agents :
```yaml
dependencies:
  firebase_auth: ^latest
```

### 2. Storage
Pour les photos de véhicules :
```yaml
dependencies:
  firebase_storage: ^latest
```

### 3. Cloud Functions
Notifications automatiques quand véhicule remorqué

### 4. Analytics
Suivre les statistiques d'utilisation

---

## 📞 Support

**En cas de problème** :
1. Vérifiez les logs : `flutter logs`
2. Console Firebase : https://console.firebase.google.com/
3. Documentation : https://firebase.flutter.dev/

---

## ✅ Checklist de Configuration

- [ ] Projet Firebase créé
- [ ] App Android ajoutée
- [ ] google-services.json placé dans android/app/
- [ ] Firestore activé
- [ ] Règles de sécurité configurées
- [ ] FlutterFire CLI utilisé (optionnel mais recommandé)
- [ ] App testée avec `flutter run`
- [ ] Véhicule test enregistré
- [ ] Données visibles dans Firebase Console
- [ ] Persistence testée (redémarrage app)

---

**🎉 Une fois configuré, votre système de remorquage sera 100% dynamique et persistant !**

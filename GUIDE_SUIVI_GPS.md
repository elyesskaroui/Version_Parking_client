# 🗺️ Guide du Suivi GPS en Temps Réel

## ✨ Qu'est-ce qui a été ajouté ?

### 1. **Bouton de Simulation GPS** 🟣➡️🟢

Un nouveau bouton **violet/vert** en bas à droite qui permet de simuler le mouvement GPS dans Chrome.

#### Fonctionnalité :
- **Violet** = Simulation arrêtée (cliquez pour démarrer)
- **Vert** = Simulation active (cliquez pour arrêter)
- **Icône** : 
  - ▶️ Navigation (quand arrêté)
  - ⏸️ Pause (quand actif)

---

## 📋 Ce qui a été modifié dans le code

### **A. Imports ajoutés**
```dart
import 'dart:async';  // Pour Timer
```

### **B. Variables d'état ajoutées**
```dart
// Variables pour la simulation GPS
Timer? _simulationTimer;
bool isSimulating = false;
```

### **C. Nouvelle fonction `_simulateMovement()`**

Cette fonction permet de :
- ✅ Démarrer/arrêter une simulation GPS automatique
- ✅ Simuler un mouvement réaliste (~36 km/h)
- ✅ Mettre à jour la position toutes les 2 secondes
- ✅ Déplacer la carte automatiquement
- ✅ Calculer la distance parcourue
- ✅ Afficher la vitesse et la direction

**Code complet :**
```dart
void _simulateMovement() {
  if (isSimulating) {
    // Arrêter la simulation
    _simulationTimer?.cancel();
    setState(() {
      isSimulating = false;
    });
    _showSnackBar('🛑 Simulation GPS arrêtée');
    return;
  }
  
  // Démarrer la simulation
  setState(() {
    isSimulating = true;
    followUserLocation = true; // Activer le suivi automatique
  });
  
  _showSnackBar('🚗 Simulation GPS démarrée (appuyez à nouveau pour arrêter)');
  
  // Simuler un mouvement toutes les 2 secondes
  _simulationTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
    if (currentLocation == null || !isSimulating) {
      timer.cancel();
      return;
    }
    
    // Simuler un déplacement de ~20 mètres vers le nord-est
    double newLat = currentLocation!.latitude! + 0.0002; // ~22 mètres
    double newLng = currentLocation!.longitude! + 0.0002; // ~18 mètres
    
    // Calculer la distance parcourue
    if (previousLocation != null) {
      final distance = _calculateDistance(
        previousLocation!,
        LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
      );
      totalDistance += distance;
    }
    
    setState(() {
      previousLocation = currentLocation != null 
          ? LatLng(currentLocation!.latitude!, currentLocation!.longitude!)
          : null;
          
      currentLocation = LocationData.fromMap({
        'latitude': newLat,
        'longitude': newLng,
        'accuracy': 10.0,
        'altitude': 0.0,
        'speed': 10.0, // 10 m/s = 36 km/h
        'speed_accuracy': 1.0,
        'heading': 45.0, // Direction nord-est
        'time': DateTime.now().millisecondsSinceEpoch.toDouble(),
      });
      
      currentSpeed = 36.0; // km/h
      currentHeading = 45.0;
      
      _updateCurrentLocationMarker();
      
      // Si le suivi est activé, déplacer la carte
      if (followUserLocation) {
        mapController.move(
          LatLng(newLat, newLng),
          mapController.camera.zoom,
        );
      }
    });
  });
}
```

### **D. Bouton ajouté dans l'interface**
```dart
Container(
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    boxShadow: [
      BoxShadow(
        color: (isSimulating ? Colors.green : Colors.purple).withOpacity(0.3),
        blurRadius: 15,
        spreadRadius: 3,
      ),
    ],
  ),
  child: FloatingActionButton(
    heroTag: "simulate",
    onPressed: _simulateMovement,
    backgroundColor: isSimulating ? Colors.green.shade600 : Colors.purple.shade600,
    elevation: 8,
    tooltip: isSimulating ? 'Arrêter simulation GPS' : 'Démarrer simulation GPS',
    child: Icon(
      isSimulating ? Icons.pause : Icons.navigation,
      color: Colors.white,
      size: 28,
    ),
  ),
),
```

### **E. Nettoyage dans `dispose()`**
```dart
@override
void dispose() {
  _pulseController.dispose();
  _simulationTimer?.cancel();  // ← Nouveau : Arrêter le timer
  super.dispose();
}
```

---

## 🚀 Comment utiliser

### **Option 1 : Simulation GPS (Chrome/Web)** 🖥️

1. **Lancer l'application** dans Chrome
2. **Cliquer sur le bouton violet** (icône navigation) en bas à droite
3. **Observer** :
   - Le bouton devient **vert** ✅
   - Votre position **se déplace automatiquement** toutes les 2 secondes
   - La carte **suit votre mouvement** automatiquement
   - Le marqueur bleu **se met à jour**
4. **Pour arrêter** : Cliquez à nouveau sur le bouton vert

### **Option 2 : GPS Réel (Téléphone)** 📱

Pour tester avec le **vrai GPS** sur votre téléphone :

1. **Connecter votre téléphone** via USB
2. **Activer le mode développeur** sur Android
3. **Lancer** :
   ```bash
   flutter devices
   flutter run
   ```
4. L'application utilisera **automatiquement** votre GPS réel !

---

## 🎯 Fonctionnalités du Suivi GPS

### **Déjà présent dans le code :**

✅ **Suivi automatique** :
```dart
bool followUserLocation = true;  // Active par défaut
```

✅ **Mise à jour en temps réel** :
```dart
location.onLocationChanged.listen((LocationData newLocation) {
  // Met à jour la position chaque seconde
  // Distance minimale : 10 mètres
});
```

✅ **Configuration haute précision** :
```dart
await location.changeSettings(
  accuracy: LocationAccuracy.high,
  interval: 1000,        // 1 seconde
  distanceFilter: 10,    // 10 mètres minimum
);
```

✅ **Calculs automatiques** :
- Vitesse (km/h)
- Direction (degrés)
- Distance parcourue (mètres)

✅ **Suivi de caméra intelligent** :
```dart
if (followUserLocation) {
  mapController.move(
    LatLng(newLocation.latitude!, newLocation.longitude!),
    mapController.camera.zoom,
  );
}
```

✅ **Désactivation manuelle** :
- Touchez la carte → le suivi s'arrête
- Cliquez sur le bouton GPS → le suivi reprend

---

## 🎨 Boutons Flottants (de haut en bas)

| Bouton | Couleur | Fonction |
|--------|---------|----------|
| 🟣/🟢 Navigation | Violet/Vert | Simuler GPS (Chrome uniquement) |
| 🔴 Clear | Rouge | Annuler la navigation |
| 🔵/🟢 GPS | Bleu/Vert | Activer/désactiver le suivi |

---

## ⚙️ Paramètres de Simulation

Vous pouvez modifier dans `_simulateMovement()` :

```dart
// Fréquence de mise à jour
Timer.periodic(const Duration(seconds: 2), ...)  // Toutes les 2 secondes

// Distance par étape
double newLat = currentLocation!.latitude! + 0.0002;  // ~22 mètres

// Vitesse simulée
'speed': 10.0,  // 10 m/s = 36 km/h

// Direction
'heading': 45.0,  // 45° = Nord-Est
```

### Directions possibles :
- **0°** = Nord ↑
- **45°** = Nord-Est ↗
- **90°** = Est →
- **135°** = Sud-Est ↘
- **180°** = Sud ↓
- **225°** = Sud-Ouest ↙
- **270°** = Ouest ←
- **315°** = Nord-Ouest ↖

---

## 🐛 Pourquoi Chrome ne bouge pas sans simulation ?

**Chrome ne peut pas accéder au GPS réel de votre ordinateur !**

Chrome utilise :
- 🌐 **Adresse IP** pour une position approximative
- 📍 **Position fixe** (généralement votre ville)
- ❌ **Pas de mouvement réel**

**Solutions :**
1. ✅ Utiliser le **bouton de simulation** (violet)
2. ✅ Tester sur un **téléphone réel** avec `flutter run`
3. ✅ Utiliser un **émulateur Android/iOS** avec localisation simulée

---

## 📱 Test sur Appareil Physique

```bash
# 1. Vérifier les appareils connectés
flutter devices

# 2. Lancer sur l'appareil
flutter run

# 3. Ou spécifier l'appareil
flutter run -d <device-id>
```

Sur téléphone, le GPS **fonctionnera automatiquement** :
- ✅ Suivi en temps réel
- ✅ Vitesse réelle
- ✅ Direction réelle
- ✅ Pas besoin de simulation

---

## 💡 Astuces

1. **Activer le suivi** : Bouton GPS (bleu → vert)
2. **Voir votre position** : Le marqueur bleu pulse
3. **Simuler le mouvement** : Bouton violet (Chrome uniquement)
4. **Arrêter le suivi** : Touchez la carte
5. **Reprendre le suivi** : Cliquez sur le bouton GPS

---

## ✅ Résumé

| Fonctionnalité | Statut | Chrome | Téléphone |
|----------------|--------|--------|-----------|
| Position initiale | ✅ | ✅ | ✅ |
| Suivi temps réel | ✅ | ⚠️ Simulation | ✅ GPS réel |
| Marqueur bleu | ✅ | ✅ | ✅ |
| Caméra suit | ✅ | ✅ | ✅ |
| Calculs (vitesse, etc.) | ✅ | ✅ | ✅ |

**⚠️ Chrome** = Utilisez le bouton de simulation violet  
**✅ Téléphone** = GPS réel automatique

---

🎉 **Votre application a maintenant un suivi GPS complet et professionnel !**

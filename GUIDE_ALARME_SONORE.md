# 🔊 Guide : Alarme Sonore - Parking Timer

## ✅ Fonctionnalité Implémentée

L'application joue maintenant une **alarme sonore en boucle** quand le temps de stationnement est terminé !

---

## 🎵 Options pour obtenir le son d'alarme

### **Option 1 : Télécharger un son gratuit (RECOMMANDÉ)**

1. Visitez un site de sons gratuits :
   - **Pixabay Sounds** : https://pixabay.com/sound-effects/search/alarm/
   - **Freesound** : https://freesound.org/search/?q=alarm
   - **Zapsplat** : https://www.zapsplat.com/sound-effect-category/alarms-and-sirens/

2. Téléchargez un fichier MP3 d'alarme (ex: "alarm-clock.mp3")

3. Placez le fichier dans le dossier :
   ```
   flutter_application_1/assets/sounds/alarm.mp3
   ```

4. Le code utilisera automatiquement ce fichier !

---

### **Option 2 : Utiliser une URL en ligne (TEST RAPIDE)**

Si vous voulez tester rapidement **SANS télécharger de fichier**, le code peut jouer un son depuis une URL.

**Modifiez le fichier `Timer.dart` ligne ~308** :

```dart
// Remplacez cette ligne :
await _audioPlayer.play(AssetSource('alarm.mp3'));

// Par cette ligne (URL en ligne) :
await _audioPlayer.play(UrlSource('https://www.soundjay.com/misc/sounds/bell-ringing-05.mp3'));
```

⚠️ **Inconvénient** : Nécessite une connexion Internet

---

### **Option 3 : Créer votre propre son**

Utilisez des apps comme :
- **Audacity** (gratuit, PC/Mac)
- **GarageBand** (Mac/iOS)
- **FL Studio Mobile** (Android/iOS)

Exportez en MP3 et placez dans `assets/sounds/alarm.mp3`

---

## 📦 Installation du Package

Le package **audioplayers** a été ajouté au `pubspec.yaml`.

**Installez-le avec** :

```powershell
flutter pub get
```

---

## 🧪 Test de l'Alarme

### **MODE TEST ACTIVÉ**

Le timer est en mode test pour faciliter les vérifications :
- **30 minutes** = 30 secondes
- **Alerte à 5 min** = Alerte à 5 secondes

### **Scénario de test** :

1. ✅ Configurez : **30 min** de durée
2. ✅ **Attendez 30 secondes**
3. 🔊 **L'alarme sonnera en boucle** !
4. ⏹️ Cliquez sur **"ARRÊTER L'ALARME"** pour la stopper

---

## 🎨 Caractéristiques de l'Alarme

✅ **Son en boucle** - L'alarme se répète jusqu'à l'arrêt  
✅ **Volume maximum** - Impossible de la manquer  
✅ **Arrêt manuel** - Bouton clair pour stopper  
✅ **Nettoyage automatique** - L'alarme s'arrête si l'app se ferme  
✅ **Fallback vibrations** - Si le son échoue, l'app vibre  

---

## 🔧 Code Principal

### **Méthodes ajoutées dans `Timer.dart`** :

```dart
// Jouer l'alarme en boucle
Future<void> _playAlarm() async {
  await _audioPlayer.setReleaseMode(ReleaseMode.loop);
  await _audioPlayer.setVolume(1.0);
  await _audioPlayer.play(AssetSource('alarm.mp3'));
}

// Arrêter l'alarme
Future<void> _stopAlarm() async {
  await _audioPlayer.stop();
  _isAlarmPlaying = false;
}
```

### **Déclenchement automatique** :

L'alarme démarre automatiquement dans `_showTimeUpDialog()` quand `_remainingSeconds == 0`.

---

## 🚀 Lancer l'Application

```powershell
flutter pub get
flutter run
```

---

## 📱 Permissions Android/iOS

### **Android** (`android/app/src/main/AndroidManifest.xml`)

Le package `audioplayers` ajoute automatiquement les permissions nécessaires.

### **iOS** (optionnel)

Si vous utilisez des sons depuis une URL, ajoutez dans `ios/Runner/Info.plist` :

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

---

## ⚙️ Passer en Mode Production

Quand vous êtes prêt pour la production, restaurez les vraies durées :

**Dans `Timer.dart` ligne ~45** :

```dart
// MODE TEST (ACTUEL)
_remainingSeconds = widget.durationInMinutes; // 30 min = 30 sec

// MODE PRODUCTION (décommentez)
// _remainingSeconds = widget.durationInMinutes * 60; // 30 min = 1800 sec
```

**Ligne ~100** :

```dart
// MODE TEST (ACTUEL)
final alertThresholdSeconds = widget.alertMinutesBefore; // 5 min = 5 sec

// MODE PRODUCTION (décommentez)
// final alertThresholdSeconds = widget.alertMinutesBefore * 60; // 5 min = 300 sec
```

---

## 🎯 Résumé

| Fonctionnalité | État |
|----------------|------|
| 🔊 Alarme sonore | ✅ Implémentée |
| 🔁 Lecture en boucle | ✅ Active |
| 📢 Volume maximum | ✅ 100% |
| ⏹️ Arrêt manuel | ✅ Bouton dédié |
| 🧹 Nettoyage auto | ✅ Dans dispose() |
| 📳 Fallback vibration | ✅ Si son échoue |
| 🧪 Mode test | ✅ Activé (sec au lieu de min) |

---

## 📝 Notes Importantes

1. **Fichier audio requis** : Téléchargez `alarm.mp3` et placez-le dans `assets/sounds/`
2. **Installation** : Exécutez `flutter pub get` après modification du pubspec.yaml
3. **Test rapide** : Mode test activé (30 min = 30 sec)
4. **Production** : N'oubliez pas de restaurer les vraies durées (×60)

---

🎉 **Votre alarme de parking est prête !**

# 🧪 GUIDE DE TEST - Système d'Alertes

## ⚡ MODE TEST RAPIDE ACTIVÉ !

Le code a été modifié pour permettre des tests **ultra-rapides** :
- Les **minutes** sont converties en **secondes**
- 30 minutes → 30 secondes
- Alerte à 5 minutes → Alerte à 5 secondes

---

## 📋 SCÉNARIOS DE TEST

### ✅ Test 1 : Alerte à 5 secondes (Recommandé)

**Configuration :**
```
1. Lancez : flutter run
2. Sur TimerScreen :
   - Durée : Sélectionnez "30min"
   - Alertes : Activez (switch ON)
   - Délai : Réglez à "5 min" (sera 5 secondes en mode test)
3. Appuyez sur "START TRACKING"
```

**Résultat attendu :**
```
⏱️ 00:30 → Timer démarre (30 secondes au lieu de 30 minutes)
⏱️ 00:25 → ...
⏱️ 00:20 → ...
⏱️ 00:15 → ...
⏱️ 00:10 → ...
⏱️ 00:05 → 🔔 ALERTE ! (Dialog orange apparaît + vibration)
⏱️ 00:00 → Temps écoulé
```

**Temps total du test : 30 secondes** ✨

---

### ✅ Test 2 : Alerte à 10 secondes

**Configuration :**
```
1. Durée : "1h" (sera 60 secondes)
2. Alertes : ON
3. Délai : "10 min" (sera 10 secondes)
```

**Résultat attendu :**
```
⏱️ 01:00 → Timer démarre
⏱️ 00:50 → ...
⏱️ 00:10 → 🔔 ALERTE !
⏱️ 00:00 → Fin
```

**Temps total : 1 minute**

---

### ✅ Test 3 : Sans alerte

**Configuration :**
```
1. Durée : "2h" (sera 120 secondes = 2 minutes)
2. Alertes : OFF (désactivez le switch)
```

**Résultat attendu :**
```
⏱️ 02:00 → Timer démarre
⏱️ 01:00 → ... (pas d'alerte)
⏱️ 00:00 → Fin (pas d'alerte)
```

**Temps total : 2 minutes**

---

### ✅ Test 4 : Différentes durées

**Test rapide de toutes les options :**

| Sélection | Durée Réelle (Mode Test) | Alerte à 5 "min" | Temps Total |
|-----------|--------------------------|------------------|-------------|
| 30min     | 30 secondes              | 5 secondes       | 30s         |
| 1h        | 60 secondes              | 5 secondes       | 1 min       |
| 2h        | 120 secondes             | 5 secondes       | 2 min       |
| 4h        | 240 secondes             | 5 secondes       | 4 min       |

---

## 🎯 CHECKLIST DE VÉRIFICATION

### Interface (TimerScreen)

- [ ] **Sélecteur de durée** fonctionne
  - [ ] Les 4 boutons sont cliquables
  - [ ] Feedback haptique sur le clic
  - [ ] Animation de sélection (orange)
  - [ ] Un seul bouton sélectionné à la fois

- [ ] **Aperçu du coût** se met à jour
  - [ ] Change selon la durée sélectionnée
  - [ ] Affiche le bon montant en AED
  - [ ] Animation fluide lors du changement

- [ ] **Options d'alertes**
  - [ ] Switch fonctionne (ON/OFF)
  - [ ] Options apparaissent/disparaissent
  - [ ] Boutons +/- fonctionnent
  - [ ] Limite min : 5 minutes
  - [ ] Limite max : 30 minutes
  - [ ] Feedback haptique sur chaque clic

- [ ] **Bouton historique**
  - [ ] S'ouvre au clic
  - [ ] Dialog s'affiche correctement
  - [ ] Bouton "Got it" ferme le dialog

### Timer (TimerDialog)

- [ ] **Initialisation**
  - [ ] Timer démarre avec la bonne durée
  - [ ] Affichage correct du temps (MM:SS)
  - [ ] Animations démarrent

- [ ] **Décompte**
  - [ ] Le temps diminue seconde par seconde
  - [ ] L'affichage se met à jour
  - [ ] Le cercle de progression diminue

- [ ] **Alerte**
  - [ ] Se déclenche au bon moment
  - [ ] Vibration (heavyImpact)
  - [ ] Dialog orange s'affiche
  - [ ] Message correct ("Only X minutes remaining")
  - [ ] Boutons fonctionnent (Dismiss / Got it)
  - [ ] Ne se déclenche qu'une seule fois

- [ ] **Fin du timer**
  - [ ] Dialog "Temps écoulé" s'affiche
  - [ ] Timer s'arrête
  - [ ] Possibilité de fermer

---

## 🎬 DÉROULEMENT COMPLET D'UN TEST

### Étape par étape :

```
┌─────────────────────────────────────────────────────┐
│ 1. LANCEMENT                                        │
├─────────────────────────────────────────────────────┤
│ $ flutter run                                       │
│ ✅ App se lance                                      │
│ ✅ TimerScreen s'affiche                             │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│ 2. CONFIGURATION                                    │
├─────────────────────────────────────────────────────┤
│ ✅ Tap sur "30min"                                   │
│    → Animation orange                                │
│    → Coût : 0.50 AED (si 1 AED/h)                   │
│                                                     │
│ ✅ Alertes : ON (déjà activé par défaut)            │
│                                                     │
│ ✅ Délai : 5 min                                     │
│    → Tap sur "-" jusqu'à 5                          │
│    → Affichage "5 min before"                       │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│ 3. DÉMARRAGE                                        │
├─────────────────────────────────────────────────────┤
│ ✅ Tap sur "START TRACKING"                          │
│    → Feedback haptique                               │
│    → TimerDialog s'ouvre                             │
│    → Timer affiche 00:30                             │
│    → Animations démarrent                            │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│ 4. OBSERVATION (Attendre...)                        │
├─────────────────────────────────────────────────────┤
│ 00:30 → Début                                       │
│ 00:29 → Décompte                                    │
│ 00:28 → ...                                         │
│ ...                                                 │
│ 00:06 → Presque l'alerte                           │
│ 00:05 → 🔔 ALERTE DÉCLENCHÉE !                      │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│ 5. VÉRIFICATION DE L'ALERTE                         │
├─────────────────────────────────────────────────────┤
│ ✅ Dialog orange apparaît                            │
│ ✅ Icône cloche animée visible                       │
│ ✅ Titre "⏰ Time Alert!"                            │
│ ✅ Message "Only 5 minutes remaining"                │
│ ✅ Vibration ressentie                               │
│ ✅ 2 boutons : Dismiss / Got it!                     │
│                                                     │
│ Action : Tap sur "Got it!"                          │
│ ✅ Dialog se ferme                                   │
│ ✅ Timer continue en arrière-plan                    │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│ 6. FIN DU TIMER                                     │
├─────────────────────────────────────────────────────┤
│ 00:04 → Encore 4 secondes                          │
│ 00:03 → ...                                         │
│ 00:02 → ...                                         │
│ 00:01 → ...                                         │
│ 00:00 → ⏰ TEMPS ÉCOULÉ !                           │
│                                                     │
│ ✅ Dialog "Temps écoulé" apparaît                    │
│ ✅ Possibilité de fermer                             │
└─────────────────────────────────────────────────────┘
```

---

## 🐛 RÉSOLUTION DE PROBLÈMES

### Problème 1 : L'alerte ne se déclenche pas

**Causes possibles :**
- Switch alertes = OFF → Vérifiez qu'il est ON
- Mauvais délai → L'alerte se déclenche à l'instant exact
- Timer trop rapide → Vous avez manqué le moment exact

**Solution :**
Utilisez une durée plus longue (1h = 60s en mode test) avec alerte à 10 secondes

---

### Problème 2 : Le timer affiche des minutes au lieu de secondes

**Cause :** Mode test non activé

**Solution :**
Vérifiez dans `Timer.dart` ligne ~43 :
```dart
_remainingSeconds = widget.durationInMinutes; // ✅ Doit être sans * 60
```

---

### Problème 3 : Vibration ne fonctionne pas

**Cause :** Émulateur ou mode silencieux

**Solution :**
- Testez sur un **vrai appareil**
- Vérifiez que le volume n'est pas en mode silencieux

---

### Problème 4 : Dialog ne s'affiche pas

**Cause :** Conflit de navigation

**Solution :**
- Redémarrez l'app : `flutter run`
- Vérifiez la console pour les erreurs

---

## 🔄 RETOUR EN MODE PRODUCTION

**Important !** Une fois les tests terminés, restaurez le mode production :

### Dans `Timer.dart` ligne ~43-44 :

**Mode Test (actuel) :**
```dart
_remainingSeconds = widget.durationInMinutes; // ⚡ TEST
```

**Mode Production (à restaurer) :**
```dart
_remainingSeconds = widget.durationInMinutes * 60; // ✅ PROD
```

### Dans `Timer.dart` ligne ~96 :

**Mode Test (actuel) :**
```dart
final alertThresholdSeconds = widget.alertMinutesBefore; // ⚡ TEST
```

**Mode Production (à restaurer) :**
```dart
final alertThresholdSeconds = widget.alertMinutesBefore * 60; // ✅ PROD
```

---

## 📊 RÉSULTATS ATTENDUS

### ✅ Tous les tests passent si :

1. **Interface réactive** : Chaque interaction donne un feedback
2. **Calculs corrects** : Le coût s'ajuste selon la durée
3. **Timer précis** : Décompte seconde par seconde
4. **Alerte ponctuelle** : Se déclenche au moment exact
5. **Alertes configurables** : ON/OFF et délai fonctionnent
6. **Pas de bugs** : Aucune erreur dans la console
7. **Animations fluides** : Pas de lag ou freeze

---

## 🎯 COMMANDES UTILES

### Lancer l'app
```powershell
flutter run
```

### Hot reload (après modifications)
```
r
```

### Restart complet
```
R
```

### Voir les logs
```powershell
flutter logs
```

### Nettoyer et relancer
```powershell
flutter clean
flutter pub get
flutter run
```

---

## 📝 RAPPORT DE TEST

### Template à remplir :

```
Date : _________
Testeur : _________

┌─────────────────────────────────────────┐
│ RÉSULTATS                               │
├─────────────────────────────────────────┤
│ Sélecteur de durée     : ⬜ OK / ⬜ KO │
│ Aperçu du coût         : ⬜ OK / ⬜ KO │
│ Switch alertes         : ⬜ OK / ⬜ KO │
│ Boutons +/-            : ⬜ OK / ⬜ KO │
│ Démarrage timer        : ⬜ OK / ⬜ KO │
│ Décompte précis        : ⬜ OK / ⬜ KO │
│ Alerte à 5s            : ⬜ OK / ⬜ KO │
│ Vibration              : ⬜ OK / ⬜ KO │
│ Dialog alerte          : ⬜ OK / ⬜ KO │
│ Fin du timer           : ⬜ OK / ⬜ KO │
└─────────────────────────────────────────┘

Commentaires :
_________________________________________
_________________________________________
_________________________________________
```

---

## 🎉 CONCLUSION

Avec le **mode test activé**, vous pouvez valider toutes les fonctionnalités en **moins de 2 minutes** au lieu d'attendre 30 minutes !

**Bon test !** 🚀

---

**N'oubliez pas de restaurer le mode production après vos tests !**

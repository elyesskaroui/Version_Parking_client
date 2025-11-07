import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:ui';
import 'package:audioplayers/audioplayers.dart';

class TimerDialog extends StatefulWidget {
  final String title;
  final double pricePerHour;
  final bool autoStart;
  final int durationInMinutes;
  final bool alertEnabled;
  final int alertMinutesBefore;

  const TimerDialog({
    Key? key,
    this.title = 'Parking Session',
    this.pricePerHour = 1.0,
    this.autoStart = false,
    this.durationInMinutes = 60,
    this.alertEnabled = true,
    this.alertMinutesBefore = 10,
  }) : super(key: key);

  @override
  State<TimerDialog> createState() => _TimerDialogState();
}

class _TimerDialogState extends State<TimerDialog> with TickerProviderStateMixin {
  Timer? _timer;
  int _remainingSeconds = 3600;
  bool _isRunning = false;
  bool _alertShown = false; // Pour éviter de montrer l'alerte plusieurs fois
  Timer? _vibrationTimer; // Timer pour les vibrations répétées
  final AudioPlayer _audioPlayer = AudioPlayer(); // Lecteur audio pour l'alarme
  bool _isAlarmPlaying = false; // État de l'alarme
  
  // Mode automatique
  bool _isAutomaticMode = false;
  int _totalHoursCompleted = 0; // Nombre d'heures complètes écoulées en mode auto
  int _totalSecondsElapsed = 0; // Total secondes écoulées en mode auto

  late AnimationController _pulseController;
  late AnimationController _rotationController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    
    // Vérifier si c'est le mode automatique (durationInMinutes == -1)
    _isAutomaticMode = widget.durationInMinutes == -1;
    
    if (_isAutomaticMode) {
      // Mode automatique: commence à 1 heure
      _remainingSeconds = 3600; // 1 heure = 3600 secondes
    } else {
      // Mode normal: utilise la durée spécifiée
      _remainingSeconds = widget.durationInMinutes * 60; // Convertir minutes en secondes
    }
    
    _initializeAnimations();
    
    // Démarrer automatiquement si autoStart est true
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startTimer();
      });
    }
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);
    _pulseAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
    _rotationController = AnimationController(duration: const Duration(seconds: 60), vsync: this);
    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _rotationController, curve: Curves.linear));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _vibrationTimer?.cancel(); // Arrêter les vibrations
    _stopAlarm(); // Arrêter l'alarme
    _audioPlayer.dispose(); // Nettoyer le lecteur audio
    _pulseController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _startTimer() {
    if (_remainingSeconds <= 0 && !_isAutomaticMode) return;
    setState(() => _isRunning = true);
    _pulseController.repeat(reverse: true);
    _rotationController.repeat();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
          _totalSecondsElapsed++; // Incrémenter le total en mode auto
          
          // Vérifier si on doit afficher l'alerte (seulement en mode normal)
          if (!_isAutomaticMode) {
            _checkAndShowAlert();
          }
        } else {
          // Timer atteint 0
          if (_isAutomaticMode) {
            // Mode automatique: recommencer un cycle d'1 heure
            _totalHoursCompleted++;
            _remainingSeconds = 3600; // 1 heure = 3600 secondes
            
            // Alarme toutes les heures
            _playHourlyAlarm();
          } else {
            // Mode normal: arrêter et afficher le dialog
            _stopTimer();
            _showTimeUpDialog();
          }
        }
      });
    });
    HapticFeedback.mediumImpact();
  }

  void _checkAndShowAlert() {
    // Si les alertes sont activées et qu'on n'a pas encore montré l'alerte
    if (widget.alertEnabled && !_alertShown) {
      // Convertir les minutes en secondes
      final alertThresholdSeconds = widget.alertMinutesBefore * 60;
      
      // Si le temps restant est inférieur ou égal au seuil d'alerte
      if (_remainingSeconds <= alertThresholdSeconds) {
        _alertShown = true;
        _showAlertNotification();
      }
    }
  }

  void _showAlertNotification() {
    // Première vibration immédiate
    HapticFeedback.heavyImpact();
    
    // Démarrer les vibrations répétées toutes les 10 secondes
    _vibrationTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      HapticFeedback.heavyImpact();
      print('🔔 Vibration d\'alerte !'); // Pour debug
    });
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async {
            // Arrêter les vibrations quand le dialog se ferme
            _vibrationTimer?.cancel();
            return true;
          },
          child: Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.white.withOpacity(0.95),
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Color(0xFFFF9500).withOpacity(0.3),
                blurRadius: 40,
                offset: Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icône animée
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFFFF9500).withOpacity(0.5),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.notifications_active_rounded,
                  color: Colors.white,
                  size: 48,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '⏰ Time Alert!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2C2C2E),
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Only ${widget.alertMinutesBefore} minutes remaining',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF8E8E93),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Color(0xFFFFB800).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Consider extending your parking time',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFFFF9500),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _vibrationTimer?.cancel(); // Arrêter les vibrations
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F7),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'Dismiss',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF8E8E93),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _vibrationTimer?.cancel(); // Arrêter les vibrations
                        Navigator.pop(context);
                        // Ici, vous pouvez ajouter la logique pour prolonger la session
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFFFF9500).withOpacity(0.4),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          'Got it!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
          ),
        );
      },
    ).then((_) {
      // S'assurer que les vibrations sont arrêtées quand le dialog se ferme
      _vibrationTimer?.cancel();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
    _pulseController.stop();
    _rotationController.stop();
    HapticFeedback.lightImpact();
  }

  // 🔊 Jouer l'alarme quand le temps est terminé
  Future<void> _playAlarm() async {
    if (_isAlarmPlaying) return;
    
    try {
      _isAlarmPlaying = true;
      // Jouer un son système en boucle
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.setVolume(1.0);
      
      // 🌐 OPTION 1 : Utiliser une URL en ligne (TEST RAPIDE - nécessite Internet)
      await _audioPlayer.play(UrlSource('https://www.soundjay.com/misc/sounds/bell-ringing-05.mp3'));
      
      // 📁 OPTION 2 : Utiliser un fichier local (PRODUCTION - téléchargez alarm.mp3)
      // Décommentez la ligne ci-dessous et commentez celle au-dessus :
      // await _audioPlayer.play(AssetSource('alarm.mp3'));
      
      print('🔊 Alarme démarrée !');
    } catch (e) {
      print('❌ Erreur lors de la lecture de l\'alarme: $e');
      // Fallback: vibrations continues
      HapticFeedback.heavyImpact();
    }
  }

  // 🔇 Arrêter l'alarme
  Future<void> _stopAlarm() async {
    if (!_isAlarmPlaying) return;
    
    try {
      await _audioPlayer.stop();
      _isAlarmPlaying = false;
      print('🔇 Alarme arrêtée !');
    } catch (e) {
      print('❌ Erreur lors de l\'arrêt de l\'alarme: $e');
    }
  }

  // 🔔 Alarme légère toutes les heures (mode automatique)
  void _playHourlyAlarm() {
    HapticFeedback.heavyImpact();
    
    // Notification visuelle
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.alarm, color: Colors.white),
            SizedBox(width: 12),
            Text(
              '${_totalHoursCompleted}h complétée${_totalHoursCompleted > 1 ? "s" : ""}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    
    print('⏰ ${_totalHoursCompleted}h complétée(s) en mode automatique');
  }

  // 📊 Résumé du mode automatique
  void _showAutoModeSummary() {
    _stopTimer();
    
    final totalMinutes = _totalSecondsElapsed ~/ 60;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    final totalCost = (_totalSecondsElapsed / 3600) * widget.pricePerHour;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Colors.white.withOpacity(0.95)],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.3),
                blurRadius: 40,
                offset: Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icône
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange, Colors.deepOrange],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_circle_outline, color: Colors.white, size: 48),
              ),
              SizedBox(height: 20),
              Text(
                'Session Terminée',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2C2C2E),
                ),
              ),
              SizedBox(height: 24),
              // Durée totale
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.access_time, color: Colors.orange, size: 32),
                        SizedBox(width: 12),
                        Text(
                          '${hours}h ${minutes}min',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Durée totale',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              // Coût total
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${totalCost.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Colors.green.shade700,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'DT',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Coût total',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              // Bouton OK
              GestureDetector(
                onTap: () {
                  Navigator.pop(context); // Fermer le dialog
                  Navigator.pop(context); // Retour à l'écran principal
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orange, Colors.deepOrange],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Terminer',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTimeUpDialog() {
    // 🔊 JOUER L'ALARME QUAND LE TEMPS EST TERMINÉ
    _playAlarm();
    
    showDialog(
      context: context,
      barrierDismissible: false, // Empêcher de fermer en cliquant ailleurs
      builder: (context) => WillPopScope(
        onWillPop: () async {
          _stopAlarm(); // Arrêter l'alarme si le dialog se ferme
          return true;
        },
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.alarm_rounded, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text('Temps écoulé!')
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Votre temps de stationnement est terminé.'),
              SizedBox(height: 12),
              Icon(
                Icons.volume_up_rounded,
                color: Colors.orange,
                size: 48,
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                _stopAlarm(); // Arrêter l'alarme
                Navigator.pop(context);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('ARRÊTER L\'ALARME'),
            )
          ],
        ),
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // Calcul du coût
    final double currentCost;
    if (_isAutomaticMode) {
      // Mode auto: calculer basé sur le total de secondes écoulées
      currentCost = (_totalSecondsElapsed / 3600) * widget.pricePerHour;
    } else {
      // Mode normal: calculer basé sur temps écoulé
      final elapsedSeconds = (widget.durationInMinutes * 60) - _remainingSeconds;
      currentCost = (elapsedSeconds / 3600) * widget.pricePerHour;
    }
    
    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(0.7),
              Colors.black.withOpacity(0.85),
              Colors.black.withOpacity(0.95),
            ],
          ),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: SafeArea(
            child: Stack(
              children: [
                // Cercles décoratifs en arrière-plan
                Positioned(
                  top: -100,
                  right: -100,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.orange.withOpacity(0.1),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -150,
                  left: -150,
                  child: Container(
                    width: 400,
                    height: 400,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.orange.withOpacity(0.08),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                
                // Contenu principal
                Column(
                  children: [
                    // Header avec flèche de retour
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          // Bouton retour
                          GestureDetector(
                            onTap: () {
                              if (_isAutomaticMode && _isRunning) {
                                // En mode auto, afficher un résumé avant de quitter
                                _showAutoModeSummary();
                              } else {
                                Navigator.pop(context);
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          
                          SizedBox(width: 16),
                          
                          // Titre
                          Expanded(
                            child: Text(
                              'My Bookings',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          
                          // Notification
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.notifications_outlined,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Titre "Active Now"
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            margin: EdgeInsets.only(bottom: 30),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.green.withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Active Now',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          // Timer circulaire
                          AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _isRunning ? _pulseAnimation.value : 1.0,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Cercle de rotation extérieur
                                    AnimatedBuilder(
                                      animation: _rotationAnimation,
                                      builder: (context, child) {
                                        return Transform.rotate(
                                          angle: _rotationAnimation.value * 2 * 3.14159,
                                          child: Container(
                                            width: 280,
                                            height: 280,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.orange.withOpacity(0.2),
                                                width: 2,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    
                                    // Progress circle
                                    SizedBox(
                                      width: 260,
                                      height: 260,
                                      child: CircularProgressIndicator(
                                        value: _remainingSeconds / 3600.0,
                                        strokeWidth: 4,
                                        backgroundColor: Colors.white.withOpacity(0.1),
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          _isRunning ? Colors.orange : Colors.grey,
                                        ),
                                      ),
                                    ),
                                    
                                    // Cercle intérieur avec contenu
                                    Container(
                                      width: 230,
                                      height: 230,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white.withOpacity(0.05),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.1),
                                          width: 1,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            // Icône voiture
                                            Container(
                                              width: 50,
                                              height: 50,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.grey.shade600,
                                              ),
                                              child: Icon(
                                                Icons.directions_car,
                                                color: Colors.white,
                                                size: 28,
                                              ),
                                            ),
                                            
                                            SizedBox(height: 6),
                                            
                                            // Label "PARKING TIMER"
                                            Text(
                                              _isAutomaticMode ? 'AUTO MODE' : 'PARKING TIMER',
                                              style: TextStyle(
                                                color: _isAutomaticMode ? Colors.orange.shade400 : Colors.grey.shade400,
                                                fontSize: 8,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 1.0,
                                              ),
                                            ),
                                            
                                            if (_isAutomaticMode) ...[
                                              SizedBox(height: 2),
                                              Text(
                                                '${_totalHoursCompleted}h complétée${_totalHoursCompleted != 1 ? "s" : ""}',
                                                style: TextStyle(
                                                  color: Colors.orange.shade300,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                            
                                            SizedBox(height: 6),
                                            
                                            // Temps
                                            Text(
                                              _formatTime(_remainingSeconds),
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 26,
                                                fontWeight: FontWeight.w300,
                                                letterSpacing: 2,
                                                fontFeatures: [FontFeature.tabularFigures()],
                                              ),
                                            ),
                                            
                                            SizedBox(height: 6),
                                            
                                            // Coût
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.amber.shade700.withOpacity(0.25),
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: Colors.amber.shade600.withOpacity(0.5),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Text(
                                                '${currentCost.toStringAsFixed(2)} DT',
                                                style: TextStyle(
                                                  color: Colors.amber.shade500,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          
                          SizedBox(height: 50),
                          
                          // Boutons
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 30),
                            child: Column(
                              children: [
                                if (!_isRunning) ...[
                                  // Bouton START TRACKING
                                  Container(
                                    width: double.infinity,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFFFFB800),
                                          Color(0xFFFF9500),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(30),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.orange.withOpacity(0.4),
                                          blurRadius: 20,
                                          offset: Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: _startTimer,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(30),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.play_arrow_rounded,
                                            size: 24,
                                            color: Colors.white,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'START TRACKING',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  
                                  SizedBox(height: 16),
                                  
                                  // Bouton CLOSE TIMER
                                  Container(
                                    width: double.infinity,
                                    height: 56,
                                    child: OutlinedButton(
                                      onPressed: () {
                                        // Calculer le coût final
                                        final double finalCost;
                                        final int finalDuration;
                                        
                                        if (_isAutomaticMode) {
                                          finalCost = (_totalSecondsElapsed / 3600) * widget.pricePerHour;
                                          finalDuration = (_totalSecondsElapsed / 60).round();
                                        } else {
                                          final elapsedSeconds = (widget.durationInMinutes * 60) - _remainingSeconds;
                                          finalCost = (elapsedSeconds / 3600) * widget.pricePerHour;
                                          finalDuration = (elapsedSeconds / 60).round();
                                        }
                                        
                                        // Retourner les données de la session
                                        Navigator.pop(context, {
                                          'duration': finalDuration,
                                          'cost': finalCost,
                                        });
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        side: BorderSide(
                                          color: Colors.white.withOpacity(0.3),
                                          width: 2,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(30),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.close_rounded,
                                            size: 22,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'CLOSE TIMER',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  // Bouton STOP
                                  Container(
                                    width: double.infinity,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.red.shade600,
                                          Colors.red.shade700,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(30),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.red.withOpacity(0.4),
                                          blurRadius: 20,
                                          offset: Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        _stopTimer();
                                        Navigator.pop(context);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(30),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.stop_rounded,
                                            size: 24,
                                            color: Colors.white,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'STOP & CLOSE',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  
                                  SizedBox(height: 16),
                                  
                                  // Bouton PAUSE
                                  Container(
                                    width: double.infinity,
                                    height: 56,
                                    child: OutlinedButton(
                                      onPressed: _stopTimer,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        side: BorderSide(
                                          color: Colors.white.withOpacity(0.3),
                                          width: 2,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(30),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.pause_rounded,
                                            size: 22,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'PAUSE',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

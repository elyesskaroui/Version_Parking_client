import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Timer.dart';
import 'dart:math' as math;

class TimerScreen extends StatefulWidget {
  final String parkingName;
  final double pricePerHour;
  final String vehicleName;
  final bool autoStart;

  const TimerScreen({
    Key? key,
    this.parkingName = 'Parking Session',
    this.pricePerHour = 1.0,
    this.vehicleName = 'Your Vehicle',
    this.autoStart = false,
  }) : super(key: key);

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;

  int _selectedDuration = 60;
  bool _alertEnabled = true;
  int _alertMinutesBefore = 10;
  bool _isAutomaticMode = false; // Mode automatique (compte en montant)

  // 📜 Historique des sessions
  List<Map<String, dynamic>> _sessionHistory = [];

  // 🎨 Palette PREMIUM - Orange Theme comme l'image
  static const Color primaryOrange = Color(0xFFFF9800);
  static const Color secondaryOrange = Color(0xFFFF9800);
  static const Color accentOrange = Color(0xFFFF9800); // TOUT EN #FF9800
  static const Color lightBg = Color(0xFFFFF8F0); // Fond beige clair
  static const Color cardBg = Color(0xFFFFFFFF); // Blanc
  static const Color textPrimary = Color(0xFF1A1A1A); // Noir
  static const Color textSecondary = Color(0xFF757575); // Gris
  static const Color accentGreen = Color(0xFFFF9800); // Orange aussi

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat();
    
    _shimmerAnimation = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _showTimerDialog() async {
    HapticFeedback.mediumImpact();
    final result = await Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: false,
        barrierColor: Colors.transparent,
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: TimerDialog(
              title: widget.parkingName,
              pricePerHour: widget.pricePerHour,
              autoStart: widget.autoStart,
              durationInMinutes: _isAutomaticMode ? -1 : _selectedDuration, // -1 = mode automatique
              alertEnabled: _alertEnabled,
              alertMinutesBefore: _alertMinutesBefore,
            ),
          );
        },
      ),
    );
    
    // Ajouter à l'historique si une session a été complétée
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _sessionHistory.insert(0, {
          'duration': result['duration'] ?? _selectedDuration,
          'cost': result['cost'] ?? 0.0,
          'date': DateTime.now(),
          'isAuto': _isAutomaticMode,
        });
        // Garder seulement les 10 dernières sessions
        if (_sessionHistory.length > 10) {
          _sessionHistory = _sessionHistory.sublist(0, 10);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBg,
      body: Stack(
        children: [
          // 🌌 Background animé
          _buildAnimatedBackground(),
          
          SafeArea(
            child: Column(
              children: [
                _buildModernHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          _buildHeroTimer(),
                          const SizedBox(height: 40),
                          _buildModeSelector(),
                          const SizedBox(height: 30),
                          _buildQuickInfo(),
                          const SizedBox(height: 30),
                          if (!_isAutomaticMode) _buildModernDurationSelector(),
                          if (!_isAutomaticMode) const SizedBox(height: 20),
                          _buildCostAndAlerts(),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          _buildFloatingStartButton(),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [lightBg, cardBg, lightBg],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _shimmerAnimation,
          builder: (context, child) {
            return Stack(
              children: [
                Positioned(
                  top: -100 + (_shimmerAnimation.value * 50),
                  right: -50,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          primaryOrange.withOpacity(0.15),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -80 + (_shimmerAnimation.value * -30),
                  left: -100,
                  child: Container(
                    width: 350,
                    height: 350,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          secondaryOrange.withOpacity(0.12),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildModernHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: cardBg.withOpacity(0.6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: textSecondary.withOpacity(0.1),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: textPrimary,
                size: 20,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [primaryOrange, secondaryOrange],
                    ).createShader(bounds),
                    child: Text(
                      'Parking Timer',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: textPrimary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Text(
                    'Configure & Start',
                    style: TextStyle(
                      fontSize: 11,
                      color: textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _showHistoryDialog();
            },
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryOrange.withOpacity(0.3), secondaryOrange.withOpacity(0.2)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: primaryOrange.withOpacity(0.4),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.history_rounded,
                color: textPrimary,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroTimer() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFF9800).withOpacity(0.3), // Orange transparent
                  Color(0xFFFF9800).withOpacity(0.2), // Orange transparent
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFFFF9800).withOpacity(0.4), // Ombre orange
                  blurRadius: 60,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFF9800), Color(0xFFFF9800)], // Orange
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFFF9800).withOpacity(0.6), // Ombre orange
                        blurRadius: 30,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        color: textPrimary,
                        size: 60,
                      ),
                      SizedBox(height: 12),
                      Text(
                        _isAutomaticMode ? 'Auto Mode' : _formatDuration(_selectedDuration),
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: textPrimary,
                          letterSpacing: -1,
                        ),
                      ),
                      Text(
                        _isAutomaticMode ? 'Unlimited Time' : 'Selected Time',
                        style: TextStyle(
                          fontSize: 12,
                          color: textPrimary.withOpacity(0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                ...List.generate(8, (index) {
                  final angle = (index * 45) * math.pi / 180;
                  final radius = 110.0;
                  return Transform.translate(
                    offset: Offset(
                      radius * math.cos(angle),
                      radius * math.sin(angle),
                    ),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(0xFFFF9800), // Orange
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFFFF9800).withOpacity(0.6), // Ombre orange
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDuration(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return mins == 0 ? '${hours}h' : '${hours}h${mins}m';
  }

  Widget _buildModeSelector() {
    return Container(
      padding: EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cardBg.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Color(0xFFFF9800).withOpacity(0.3), // Bordure orange
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  _isAutomaticMode = false;
                });
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                padding: EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: !_isAutomaticMode
                      ? LinearGradient(colors: [Color(0xFFFF9800), Color(0xFFFF9800)]) // Orange
                      : null,
                  color: _isAutomaticMode ? Colors.transparent : null,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      color: !_isAutomaticMode ? textPrimary : textSecondary,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Normal',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: !_isAutomaticMode ? textPrimary : textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  _isAutomaticMode = true;
                });
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                padding: EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: _isAutomaticMode
                      ? LinearGradient(colors: [Color(0xFFFF9800), Color(0xFFFF9800)]) // Orange
                      : null,
                  color: !_isAutomaticMode ? Colors.transparent : null,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.all_inclusive_rounded,
                      color: _isAutomaticMode ? textPrimary : textSecondary,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Auto',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: _isAutomaticMode ? textPrimary : textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickInfo() {
    return Row(
      children: [
        Expanded(
          child: _buildInfoCard(
            icon: Icons.location_on_rounded,
            label: widget.parkingName,
            color: accentOrange,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildInfoCard(
            icon: Icons.directions_car_filled_rounded,
            label: widget.vehicleName,
            color: secondaryOrange,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernDurationSelector() {
    final durations = [
      {'label': '1h', 'minutes': 60, 'icon': Icons.av_timer},
      {'label': '2h', 'minutes': 120, 'icon': Icons.access_alarm},
      {'label': '3h', 'minutes': 180, 'icon': Icons.alarm_on},
      {'label': '4h', 'minutes': 240, 'icon': Icons.watch_later},
      {'label': '5h', 'minutes': 300, 'icon': Icons.pending_actions},
      {'label': '6h', 'minutes': 360, 'icon': Icons.schedule},
      {'label': '7h', 'minutes': 420, 'icon': Icons.history_toggle_off},
      {'label': '8h', 'minutes': 480, 'icon': Icons.query_builder},
      {'label': '9h', 'minutes': 540, 'icon': Icons.hourglass_bottom},
      {'label': '10h', 'minutes': 600, 'icon': Icons.timelapse},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 16),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryOrange, secondaryOrange],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.timer_outlined, color: textPrimary, size: 18),
              ),
              SizedBox(width: 12),
              Text(
                'Select Duration',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: durations.length,
            itemBuilder: (context, index) {
              final duration = durations[index];
              final isSelected = _selectedDuration == duration['minutes'];
              return Padding(
                padding: EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedDuration = duration['minutes'] as int;
                    });
                  },
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    width: 90,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(
                              colors: [primaryOrange, secondaryOrange],
                            )
                          : null,
                      color: isSelected ? null : cardBg.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected
                            ? primaryOrange.withOpacity(0.8)
                            : textSecondary.withOpacity(0.1),
                        width: isSelected ? 2 : 1.5,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: primaryOrange.withOpacity(0.5),
                                blurRadius: 20,
                                offset: Offset(0, 8),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          duration['icon'] as IconData,
                          color: isSelected ? textPrimary : textSecondary,
                          size: 28,
                        ),
                        SizedBox(height: 8),
                        Text(
                          duration['label'] as String,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isSelected ? textPrimary : textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCostAndAlerts() {
    final hours = _selectedDuration / 60;
    final totalCost = widget.pricePerHour * hours;

    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF4CAF50).withOpacity(0.15), // Vert transparent
                Color(0xFF4CAF50).withOpacity(0.05), // Vert transparent
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Color(0xFF4CAF50).withOpacity(0.3), // Bordure verte transparente
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF4CAF50).withOpacity(0.7)], // Vert
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF4CAF50).withOpacity(0.4), // Ombre verte
                      blurRadius: 15,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: textPrimary,
                  size: 32,
                ),
              ),
              SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isAutomaticMode ? 'Cost (Variable)' : 'Estimated Cost',
                      style: TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _isAutomaticMode ? '${widget.pricePerHour.toStringAsFixed(2)}/h' : totalCost.toStringAsFixed(2),
                          style: TextStyle(
                            fontSize: _isAutomaticMode ? 24 : 32,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF4CAF50), // Vert
                            letterSpacing: -1,
                            height: 1.0,
                          ),
                        ),
                        if (!_isAutomaticMode) SizedBox(width: 6),
                        if (!_isAutomaticMode) Padding(
                          padding: EdgeInsets.only(bottom: 4),
                          child: Text(
                            'DT',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF4CAF50), // Vert
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardBg.withOpacity(0.6),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: secondaryOrange.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [secondaryOrange.withOpacity(0.3), accentOrange.withOpacity(0.2)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.notifications_active_rounded,
                      color: accentOrange,
                      size: 22,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Smart Alerts',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          _isAutomaticMode 
                            ? 'Hourly reminders' 
                            : 'Get notified before time runs out',
                          style: TextStyle(
                            fontSize: 11,
                            color: textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _alertEnabled,
                    onChanged: (value) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _alertEnabled = value;
                      });
                    },
                    activeColor: accentOrange,
                    activeTrackColor: accentOrange.withOpacity(0.3),
                  ),
                ],
              ),
              if (_alertEnabled && !_isAutomaticMode) ...[
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accentOrange.withOpacity(0.15),
                        secondaryOrange.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.alarm_rounded,
                        color: accentOrange,
                        size: 20,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Alert me',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      Spacer(),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                if (_alertMinutesBefore > 5) {
                                  _alertMinutesBefore -= 5;
                                }
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: accentOrange.withOpacity(0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                Icons.remove_rounded,
                                color: accentOrange,
                                size: 18,
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [accentOrange, secondaryOrange],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: accentOrange.withOpacity(0.4),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              '$_alertMinutesBefore min',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: textPrimary,
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                if (_alertMinutesBefore < 30) {
                                  _alertMinutesBefore += 5;
                                }
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: accentOrange.withOpacity(0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                Icons.add_rounded,
                                color: accentOrange,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingStartButton() {
    return Positioned(
      left: 20,
      right: 20,
      bottom: 30,
      child: GestureDetector(
        onTap: _showTimerDialog,
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: 1.0 + ((_pulseAnimation.value - 1.0) * 0.3),
              child: Container(
                height: 70,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      primaryOrange,
                      secondaryOrange,
                      accentOrange,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(35),
                  boxShadow: [
                    BoxShadow(
                      color: primaryOrange.withOpacity(0.6),
                      blurRadius: 30,
                      offset: Offset(0, 15),
                    ),
                    BoxShadow(
                      color: accentOrange.withOpacity(0.4),
                      blurRadius: 40,
                      offset: Offset(0, 20),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(35),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withOpacity(0.3),
                              Colors.transparent,
                              Colors.black.withOpacity(0.1),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: textPrimary,
                              size: 32,
                            ),
                          ),
                          SizedBox(width: 16),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'START TIMER',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: textPrimary,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              Text(
                                'Begin parking session',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary.withOpacity(0.9),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showHistoryDialog() {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [cardBg, lightBg],
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: primaryOrange.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryOrange.withOpacity(0.4),
                blurRadius: 40,
                offset: Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryOrange, secondaryOrange],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: primaryOrange.withOpacity(0.4),
                          blurRadius: 15,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.history_rounded,
                      color: textPrimary,
                      size: 28,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'History',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          'Recent sessions',
                          style: TextStyle(
                            fontSize: 12,
                            color: textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cardBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: textSecondary.withOpacity(0.2),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: textPrimary,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 28),
              // Afficher l'historique ou le message vide
              _sessionHistory.isEmpty
                  ? Container(
                      padding: EdgeInsets.all(48),
                      decoration: BoxDecoration(
                        color: lightBg.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: textSecondary.withOpacity(0.1),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  primaryOrange.withOpacity(0.2),
                                  secondaryOrange.withOpacity(0.1),
                                ],
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.inbox_rounded,
                              color: textSecondary,
                              size: 56,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No History Yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: textPrimary,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Your parking sessions will appear here',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      constraints: BoxConstraints(maxHeight: 400),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _sessionHistory.length,
                        itemBuilder: (context, index) {
                          final session = _sessionHistory[index];
                          final duration = session['duration'] as int;
                          final cost = session['cost'] as double;
                          final date = session['date'] as DateTime;
                          final isAuto = session['isAuto'] as bool;
                          
                          return Container(
                            margin: EdgeInsets.only(bottom: 12),
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  primaryOrange.withOpacity(0.1),
                                  secondaryOrange.withOpacity(0.05),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: primaryOrange.withOpacity(0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [primaryOrange, secondaryOrange],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    isAuto ? Icons.all_inclusive : Icons.timer,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isAuto ? 'Auto Mode' : '${(duration / 60).toStringAsFixed(0)}h Session',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        '${date.day}/${date.month}/${date.year} • ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: textSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${cost.toStringAsFixed(2)} DT',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: accentGreen,
                                      ),
                                    ),
                                    if (isAuto)
                                      Text(
                                        '${(duration / 60).toStringAsFixed(1)}h',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
              SizedBox(height: 24),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryOrange, secondaryOrange],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: primaryOrange.withOpacity(0.4),
                        blurRadius: 15,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Text(
                    'Got it',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: textPrimary,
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
}

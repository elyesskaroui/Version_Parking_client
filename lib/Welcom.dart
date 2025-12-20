import 'package:flutter/material.dart';
import 'package:openstreetmap/Sign%20in%20Screen.dart';
import 'dart:ui';
import 'dart:math' as math;

class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const SplashScreen({Key? key, required this.onComplete}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _fadeController;
  late AnimationController _progressController;
  late AnimationController _buttonController;
  late AnimationController _pulseController;
  late AnimationController _particlesController;
  late AnimationController _glowController;

  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _progressAnimation;
  late Animation<double> _buttonScale;
  late Animation<double> _buttonOpacity;
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;

  bool _showButton = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimationSequence();
  }

  void _initializeAnimations() {
    // Logo animation with rotation and scale
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    _logoRotation = Tween<double>(begin: -0.5, end: 0.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );

    // Global fade
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    // Progress bar with custom curve
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOutCubic),
    );

    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _buttonScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.elasticOut),
    );

    _buttonOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.easeIn),
    );

    // Continuous pulse
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Glow effect
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Particles animation
    _particlesController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
  }

  void _startAnimationSequence() {
    _fadeController.forward();
    
    Future.delayed(const Duration(milliseconds: 200), () {
      _logoController.forward();
      _glowController.repeat(reverse: true);
    });
    
    Future.delayed(const Duration(milliseconds: 600), () {
      _progressController.forward();
      _particlesController.repeat();
    });

    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() => _showButton = true);
        _buttonController.forward();
        _pulseController.repeat(reverse: true);
      }
    });

    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && !_isLoading) {
        _navigateToSignIn();
      }
    });
  }

  void _navigateToSignIn() async {
    if (_isLoading) return;
    
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const SignInScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _fadeController.dispose();
    _progressController.dispose();
    _buttonController.dispose();
    _pulseController.dispose();
    _particlesController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFF9800),
                  Color(0xFFFF8F00),
                  Color(0xFFFF6F00),
                  Color(0xFFE65100),
                ],
                stops: [0.0, 0.3, 0.7, 1.0],
              ),
            ),
          ),
          
          // Particles effect
          AnimatedBuilder(
            animation: _particlesController,
            builder: (context, child) {
              return CustomPaint(
                painter: ParticlesPainter(_particlesController.value),
                size: Size.infinite,
              );
            },
          ),

          // Main content
          SafeArea(
            child: Center(
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  
                  // Animated logo
                  _buildAnimatedLogo(),
                  
                  const SizedBox(height: 60),
                  
                  // Title
                  _buildTitle(),
                  
                  const SizedBox(height: 20),
                  
                  // Subtitle
                  _buildSubtitle(),
                  
                  const SizedBox(height: 60),
                  
                  // Progress bar
                  _buildProgressBar(),
                  
                  const Spacer(flex: 3),
                  
                  // Button
                  if (_showButton) _buildSkipButton(),
                  
                  const SizedBox(height: 20),
                  
                  // Copyright footer
                  _buildCopyright(),
                  
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedLogo() {
    // Parking logo
    return AnimatedBuilder(
      animation: Listenable.merge([_logoScale, _pulseAnimation]),
      builder: (context, child) {
        return Transform.scale(
          scale: _logoScale.value * (_showButton ? _pulseAnimation.value : 1.0),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 25,
                  offset: const Offset(0, 12),
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: Colors.orange.withOpacity(0.3),
                  blurRadius: 40,
                  offset: const Offset(0, 20),
                  spreadRadius: -5,
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 70,
                height: 70,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Orange location pin
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Color(0xFFFF9800),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                          bottomLeft: Radius.circular(30),
                          bottomRight: Radius.circular(0),
                        ),
                      ),
                    ),
                    // White circle for letter P
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          'P',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF9800),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTitle() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          colors: [
            Colors.white,
            Colors.white.withOpacity(0.95),
          ],
        ).createShader(bounds),
        child: Text(
          'ParkEasy',
          style: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 2.0,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Text(
        _isLoading ? 'Loading...' : 'Find your spot easily',
        style: TextStyle(
          fontSize: 16,
          color: Colors.white.withOpacity(0.95),
          fontWeight: FontWeight.w400,
          letterSpacing: 0.8,
          shadows: [
            Shadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, child) {
        return Column(
          children: [
            Container(
              width: 200,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Stack(
                children: [
                  Container(
                    width: 200 * _progressAnimation.value,
                    height: 6,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white,
                          Colors.white.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withOpacity(0.5),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${(_progressAnimation.value * 100).toInt()}%',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.8),
                fontWeight: FontWeight.w500,
                letterSpacing: 1.0,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSkipButton() {
    return AnimatedBuilder(
      animation: Listenable.merge([_buttonScale, _buttonOpacity]),
      builder: (context, child) {
        return Transform.scale(
          scale: _buttonScale.value,
          child: Opacity(
            opacity: _buttonOpacity.value,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isLoading ? null : _navigateToSignIn,
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isLoading
                          ? [Colors.grey.withOpacity(0.4), Colors.grey.withOpacity(0.3)]
                          : [Colors.white.withOpacity(0.25), Colors.white.withOpacity(0.15)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withOpacity(_isLoading ? 0.3 : 0.5),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isLoading)
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      else
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      const SizedBox(width: 12),
                      Text(
                        _isLoading ? 'Loading...' : 'Get Started',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCopyright() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Text(
        '© 2025 ParkEasy. All rights reserved.',
        style: TextStyle(
          fontSize: 12,
          color: Colors.white.withOpacity(0.7),
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// Painter for ParkEasy logo - orange @ shape with white P
class ParkEasyLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final center = Offset(size.width / 2, size.height / 2);
    final orangeColor = Color(0xFFFF9800);

    // Draw orange @ shape (simple spiral)
    paint.color = orangeColor;
    
    // Large outer circle
    final outerRadius = size.width * 0.35;
    canvas.drawCircle(center, outerRadius, paint);
    
    // Cut out center with white circle (@ shape)
    paint.color = Colors.white;
    final cutoutRadius = size.width * 0.22;
    final cutoutCenter = Offset(center.dx + size.width * 0.02, center.dy);
    canvas.drawCircle(cutoutCenter, cutoutRadius, paint);
    
    // Add spiral tail (part that goes down on the right)
    paint.color = orangeColor;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        center.dx + size.width * 0.15,
        center.dy - size.height * 0.1,
        size.width * 0.12,
        size.height * 0.25,
      ),
      Radius.circular(size.width * 0.06),
    );
    canvas.drawRRect(rect, paint);
    
    // Small white circle for P (center-left)
    paint.color = Colors.white;
    final innerCircleRadius = size.width * 0.14;
    final innerCircleCenter = Offset(center.dx - size.width * 0.08, center.dy - size.height * 0.02);
    canvas.drawCircle(innerCircleCenter, innerCircleRadius, paint);

    // Draw letter P in orange
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'P',
        style: TextStyle(
          fontSize: size.width * 0.22,
          fontWeight: FontWeight.w900,
          color: orangeColor,
          fontFamily: 'Arial',
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        innerCircleCenter.dx - textPainter.width / 2,
        innerCircleCenter.dy - textPainter.height / 2 - size.height * 0.02,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Painter for particles
class ParticlesPainter extends CustomPainter {
  final double animation;
  final List<Particle> particles = [];

  ParticlesPainter(this.animation) {
    for (int i = 0; i < 30; i++) {
      particles.add(Particle(i));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    for (var particle in particles) {
      final progress = (animation + particle.offset) % 1.0;
      final x = particle.x * size.width;
      final y = progress * size.height;
      final opacity = (1 - progress) * 0.3;

      paint.color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class Particle {
  final double x;
  final double size;
  final double offset;

  Particle(int index)
      : x = (index * 0.1) % 1.0,
        size = 2 + (index % 3),
        offset = (index * 0.05) % 1.0;
}
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TicketQRCode extends StatefulWidget {
  final String ticketId;
  final String parkingLocation;
  final String vehicleNumber;
  final DateTime startTime;
  final int durationMinutes;
  final double price;

  const TicketQRCode({
    Key? key,
    required this.ticketId,
    required this.parkingLocation,
    required this.vehicleNumber,
    required this.startTime,
    required this.durationMinutes,
    this.price = 1.0, // Prix par défaut 1 DT
  }) : super(key: key);

  @override
  State<TicketQRCode> createState() => _TicketQRCodeState();
}

class _TicketQRCodeState extends State<TicketQRCode>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  // 🎨 Couleurs Orange Premium
  static const Color primaryOrange = Color(0xFFFF9800);
  static const Color secondaryOrange = Color(0xFFF39C12);
  static const Color lightOrange = Color(0xFFFFB74D);
  static const Color darkOrange = Color(0xFFE65100);
  static const Color bgColor = Color(0xFFF5F5F5);
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkText = Color(0xFF212121);
  static const Color lightText = Color(0xFF757575);
  static const Color successGreen = Color(0xFF4CAF50);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeIn,
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours > 0) {
      return mins > 0 ? '${hours}h ${mins}min' : '${hours}h';
    }
    return '${mins}min';
  }

  DateTime _getEndTime() {
    return widget.startTime.add(Duration(minutes: widget.durationMinutes));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Opacity(
                          opacity: _fadeAnimation.value,
                          child: Column(
                            children: [
                              const SizedBox(height: 20),
                              _buildSuccessHeader(),
                              const SizedBox(height: 30),
                              _buildTicketCard(),
                              const SizedBox(height: 30),
                              _buildActionButtons(),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back, color: darkText),
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'Parking Ticket',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: darkText,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [successGreen, Color(0xFF66BB6A)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle, color: white, size: 16),
                SizedBox(width: 6),
                Text(
                  'PAID',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessHeader() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primaryOrange, secondaryOrange],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: primaryOrange.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.local_parking_rounded,
            size: 40,
            color: white,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Ticket Generated!',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: darkText,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Your parking session has started',
          style: TextStyle(
            fontSize: 14,
            color: lightText,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildTicketCard() {
    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Section avec gradient orange
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryOrange, secondaryOrange],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TICKET ID',
                          style: TextStyle(
                            fontSize: 10,
                            color: white.withOpacity(0.8),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '#${widget.ticketId.substring(0, 8).toUpperCase()}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: white,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.account_balance_wallet,
                            color: white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${widget.price.toStringAsFixed(1)} DT',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: white,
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

          // Perforation line effect
          _buildPerforationLine(),

          // QR Code Section
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: primaryOrange.withOpacity(0.2),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryOrange.withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: widget.ticketId,
                    version: QrVersions.auto,
                    size: 180,
                    backgroundColor: white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: darkText,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: darkText,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Scan this code at exit',
                  style: TextStyle(
                    fontSize: 14,
                    color: lightText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Perforation line effect
          _buildPerforationLine(),

          // Details Section
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildDetailRow(
                  Icons.location_on,
                  'Parking Location',
                  widget.parkingLocation,
                ),
                const SizedBox(height: 16),
                _buildDetailRow(
                  Icons.directions_car,
                  'Vehicle Number',
                  widget.vehicleNumber,
                ),
                const SizedBox(height: 16),
                _buildDetailRow(
                  Icons.access_time,
                  'Start Time',
                  _formatDateTime(widget.startTime),
                ),
                const SizedBox(height: 16),
                _buildDetailRow(
                  Icons.timelapse,
                  'Duration',
                  _formatDuration(widget.durationMinutes),
                ),
                const SizedBox(height: 16),
                _buildDetailRow(
                  Icons.event,
                  'End Time',
                  _formatDateTime(_getEndTime()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerforationLine() {
    return Stack(
      children: [
        Container(
          height: 20,
          color: white,
        ),
        Row(
          children: List.generate(
            40,
            (index) => Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                height: 20,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                primaryOrange.withOpacity(0.1),
                secondaryOrange.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: primaryOrange,
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: lightText,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: darkText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildButton(
            'Download Ticket',
            Icons.download_rounded,
            primaryOrange,
            () {
              HapticFeedback.mediumImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle, color: white),
                      SizedBox(width: 12),
                      Text('Ticket downloaded successfully!'),
                    ],
                  ),
                  backgroundColor: successGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildButton(
            'Share',
            Icons.share_rounded,
            lightText,
            () {
              HapticFeedback.lightImpact();
              // Share functionality
            },
          ),
        ),
      ],
    );
  }

  Widget _buildButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    final isOrange = color == primaryOrange;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: isOrange
              ? const LinearGradient(
                  colors: [primaryOrange, secondaryOrange],
                )
              : null,
          color: isOrange ? null : white,
          borderRadius: BorderRadius.circular(16),
          border: isOrange
              ? null
              : Border.all(
                  color: lightText.withOpacity(0.3),
                  width: 1.5,
                ),
          boxShadow: isOrange
              ? [
                  BoxShadow(
                    color: primaryOrange.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isOrange ? white : color,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: isOrange ? white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

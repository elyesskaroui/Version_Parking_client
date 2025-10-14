import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:openstreetmap/Payement.dart';
import 'package:openstreetmap/chat.dart';
import 'package:openstreetmap/detail.dart';

class SelectParkingSlotScreen extends StatefulWidget {
  final Map<String, dynamic>? bookingData;
  
  const SelectParkingSlotScreen({Key? key, this.bookingData}) : super(key: key);
  
  @override
  _SelectParkingSlotScreenState createState() => _SelectParkingSlotScreenState();
}

class _SelectParkingSlotScreenState extends State<SelectParkingSlotScreen> 
    with TickerProviderStateMixin {
  int selectedFloor = 1;
  String? selectedSlot;
  bool isLoading = false;
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late AnimationController _chatIconController;

  // Mock data for parking slots with additional info
  Map<int, Map<String, ParkingSlotInfo>> parkingData = {
    1: {
      'A0': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A1': ParkingSlotInfo(isOccupied: true, isElectric: true),
      'A2': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'A3': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A4': ParkingSlotInfo(isOccupied: true, isElectric: true),
      'A5': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'A6': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A7': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A8': ParkingSlotInfo(isOccupied: false, isElectric: true),
      'B0': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B1': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'B2': ParkingSlotInfo(isOccupied: true, isElectric: true),
      'B3': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'B4': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B5': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B6': ParkingSlotInfo(isOccupied: false, isElectric: true),
      'B7': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B8': ParkingSlotInfo(isOccupied: true, isElectric: false),
    },
    2: {
      'A0': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'A1': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A2': ParkingSlotInfo(isOccupied: true, isElectric: true),
      'A3': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'A4': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A5': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A6': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'A7': ParkingSlotInfo(isOccupied: true, isElectric: true),
      'A8': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B0': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B1': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B2': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'B3': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B4': ParkingSlotInfo(isOccupied: false, isElectric: true),
      'B5': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'B6': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B7': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'B8': ParkingSlotInfo(isOccupied: true, isElectric: false),
    },
    3: {
      'A0': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A1': ParkingSlotInfo(isOccupied: false, isElectric: true),
      'A2': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A3': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A4': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'A5': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A6': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A7': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'A8': ParkingSlotInfo(isOccupied: true, isElectric: true),
      'B0': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'B1': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B2': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B3': ParkingSlotInfo(isOccupied: false, isElectric: true),
      'B4': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B5': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B6': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'B7': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B8': ParkingSlotInfo(isOccupied: false, isElectric: false),
    },
    4: {
      'A0': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'A1': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A2': ParkingSlotInfo(isOccupied: false, isElectric: true),
      'A3': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A4': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A5': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'A6': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A7': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'A8': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'B0': ParkingSlotInfo(isOccupied: false, isElectric: true),
      'B1': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'B2': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B3': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B4': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'B5': ParkingSlotInfo(isOccupied: true, isElectric: false),
      'B6': ParkingSlotInfo(isOccupied: true, isElectric: true),
      'B7': ParkingSlotInfo(isOccupied: false, isElectric: false),
      'B8': ParkingSlotInfo(isOccupied: true, isElectric: false),
    },
  };

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _chatIconController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    _chatIconController.dispose();
    super.dispose();
  }

  int get availableSlots {
    return parkingData[selectedFloor]!
        .values
        .where((slot) => !slot.isOccupied)
        .length;
  }

  int get totalSlots {
    return parkingData[selectedFloor]!.length;
  }

  void _showSlotInfo(String slotId) {
    final slot = parkingData[selectedFloor]![slotId]!;
    if (!slot.isOccupied) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(0xFFFFB800).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  slot.isElectric ? Icons.electric_bolt : Icons.local_parking,
                  color: slot.isElectric ? Colors.green : Color(0xFFFFB800),
                ),
              ),
              SizedBox(width: 12),
              Text('Slot $slotId'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow('Type', slot.isElectric ? 'Electric Charging' : 'Standard'),
              _buildInfoRow('Status', 'Available'),
              _buildInfoRow('Floor', '$selectedFloor${_getFloorSuffix(selectedFloor)}'),
              if (slot.isElectric)
                Container(
                  margin: EdgeInsets.only(top: 12),
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.electric_bolt, color: Colors.green, size: 16),
                      SizedBox(width: 8),
                      Text('Electric charging available', 
                          style: TextStyle(color: Colors.green, fontSize: 12)),
                    ],
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  selectedSlot = slotId;
                });
                HapticFeedback.selectionClick();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFFB800),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text('Select', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  String _getFloorSuffix(int floor) {
    switch (floor) {
      case 1: return 'st Floor';
      case 2: return 'nd Floor';
      case 3: return 'rd Floor';
      default: return 'th Floor';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.1),
        leading: Container(
          margin: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          'Select Parking Slot',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        actions: [
          Container(
            margin: EdgeInsets.all(8),
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Color(0xFFFFB800).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$availableSlots/$totalSlots',
              style: TextStyle(
                color: Color(0xFFFFB800),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FadeTransition(
            opacity: _fadeController,
            child: Column(
              children: [
                // Floor selection tabs with enhanced design
                Container(
                  margin: EdgeInsets.all(20),
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      for (int floor = 1; floor <= 4; floor++)
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (selectedFloor != floor) {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  selectedFloor = floor;
                                  selectedSlot = null;
                                });
                              }
                            },
                            child: AnimatedContainer(
                              duration: Duration(milliseconds: 200),
                              margin: EdgeInsets.only(right: floor < 4 ? 4 : 0),
                              padding: EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: selectedFloor == floor 
                                    ? Color(0xFFFFB800) 
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${floor}${floor == 1 ? 'st' : floor == 2 ? 'nd' : floor == 3 ? 'rd' : 'th'}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: selectedFloor == floor 
                                      ? Colors.white 
                                      : Colors.grey[600],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                
                // Legend
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildLegendItem(Icons.check_circle, 'Available', Colors.green),
                      _buildLegendItem(Icons.directions_car, 'Occupied', const Color.fromARGB(255, 250, 184, 2)),
                      _buildLegendItem(Icons.electric_bolt, 'Electric', const Color.fromARGB(177, 4, 186, 31)),
                    ],
                  ),
                ),

                SizedBox(height: 20),
                
                // Parking layout
                Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 20),
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Entry indicator with enhanced design
                        Container(
                          margin: EdgeInsets.only(bottom: 24),
                          child: Column(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFFFFB800).withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.login, color: Colors.white, size: 16),
                                    SizedBox(width: 8),
                                    Text(
                                      'ENTRANCE',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 12),
                              AnimatedBuilder(
                                animation: _pulseController,
                                builder: (context, child) {
                                  return Container(
                                    width: 3,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: Color(0xFFFFB800).withOpacity(
                                        0.5 + 0.5 * _pulseController.value
                                      ),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        
                        // Section labels
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'SECTION A',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.green[700],
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 60),
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'SECTION B',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.green[700],
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        SizedBox(height: 20),
                        
                        // Parking slots
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                for (int i = 0; i <= 8; i++)
                                  Container(
                                    margin: EdgeInsets.only(bottom: 16),
                                    child: Row(
                                      children: [
                                        // Left side (A slots)
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Expanded(child: _buildParkingSlot('A$i')),
                                              SizedBox(width: 12),
                                              Container(
                                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[100],
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  'A$i',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey[600],
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        
                                        // Center road with enhanced dashed line
                                        Container(
                                          width: 60,
                                          height: 55,
                                          child: CustomPaint(
                                            painter: EnhancedDashedLinePainter(),
                                            child: Container(),
                                          ),
                                        ),
                                        
                                        // Right side (B slots)
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[100],
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  'B$i',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey[600],
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 12),
                                              Expanded(child: _buildParkingSlot('B$i')),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Enhanced proceed button
                Container(
                  margin: EdgeInsets.all(20),
                  width: double.infinity,
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    child: ElevatedButton(
                      onPressed: selectedSlot != null && !isLoading ? () async {
                        setState(() {
                          isLoading = true;
                        });

                        HapticFeedback.mediumImpact();

                        // Simulation d'un appel API
                        await Future.delayed(Duration(milliseconds: 1500));

                        setState(() {
                          isLoading = false;
                        });

                        Navigator.push(
                          context,
                          MaterialPageRoute( 
                            builder: (context) => PaymentMethodScreen(
                              totalAmount: widget.bookingData!['totalPrice'].toDouble(),
                            ),
                          ),
                        );
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedSlot != null ? Color(0xFFFFB800) : Colors.grey[300],
                        padding: EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: selectedSlot != null ? 8 : 0,
                        shadowColor: Color(0xFFFFB800).withOpacity(0.3),
                      ),
                      child: isLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (selectedSlot != null) ...[
                                  Icon(Icons.lock, color: Colors.white, size: 18),
                                  SizedBox(width: 12),
                                ],
                                Text(
                                  selectedSlot != null 
                                      ? 'Reserve Slot $selectedSlot'
                                      : 'Select a slot to continue',
                                  style: TextStyle(
                                    color: selectedSlot != null ? Colors.white : Colors.grey[600],
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Chat IA Floating Button with enhanced design
          // Positioned(
          //   right: 20,
          //   bottom: 100,
          //   child: GestureDetector(
          //     onTap: () {
          //       HapticFeedback.lightImpact();
          //       Navigator.push(
          //         context,
          //         PageRouteBuilder(
          //           pageBuilder: (context, animation, secondaryAnimation) => ParkingAiChatScreen(),
          //           transitionsBuilder: (context, animation, secondaryAnimation, child) {
          //             const begin = Offset(1.0, 0.0);
          //             const end = Offset.zero;
          //             const curve = Curves.ease;
          //             var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          //             return SlideTransition(
          //               position: animation.drive(tween),
          //               child: child,
          //             );
          //           },
          //         ),
          //       );
          //     },
          //     child: AnimatedBuilder(
          //       animation: _chatIconController,
          //       builder: (context, child) {
          //         return Container(
          //           width: 65,
          //           height: 65,
          //           decoration: BoxDecoration(
          //             gradient: LinearGradient(
          //               colors: [
          //                 Color(0xFF667eea),
          //                 Color(0xFF764ba2),
          //               ],
          //               begin: Alignment.topLeft,
          //               end: Alignment.bottomRight,
          //             ),
          //             borderRadius: BorderRadius.circular(32.5),
          //             boxShadow: [
          //               BoxShadow(
          //                 color: Color(0xFF667eea).withOpacity(0.4),
          //                 blurRadius: 15,
          //                 offset: Offset(0, 8),
          //                 spreadRadius: _chatIconController.value * 3,
          //               ),
          //               BoxShadow(
          //                 color: Colors.white.withOpacity(0.3),
          //                 blurRadius: 5,
          //                 offset: Offset(-2, -2),
          //               ),
          //             ],
          //           ),
          //           child: Stack(
          //             alignment: Alignment.center,
          //             children: [
          //               Icon(
          //                 Icons.smart_toy_outlined,
          //                 color: Colors.white,
          //                 size: 28,
          //               ),
          //               // Notification badge
          //               Positioned(
          //                 top: 8,
          //                 right: 8,
          //                 child: Container(
          //                   width: 12,
          //                   height: 12,
          //                   decoration: BoxDecoration(
          //                     color: Color(0xFFFF6B6B),
          //                     borderRadius: BorderRadius.circular(6),
          //                     border: Border.all(color: Colors.white, width: 2),
          //                   ),
          //                 ),
          //               ),
          //             ],
          //           ),
          //         );
          //       },
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16),
        SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildParkingSlot(String slotId) {
    final slotInfo = parkingData[selectedFloor]![slotId]!;
    bool isSelected = selectedSlot == slotId;
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        if (!slotInfo.isOccupied) {
          if (isSelected) {
            setState(() {
              selectedSlot = null;
            });
          } else {
            _showSlotInfo(slotId);
          }
        }
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        height: 55,
        decoration: BoxDecoration(
          gradient: isSelected 
              ? LinearGradient(
                  colors: [Color(0xFFFFB800), Color(0xFFFF9500)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected 
              ? null
              : slotInfo.isOccupied 
                  ? Colors.grey[50]
                  : Colors.white,
          border: Border.all(
            color: isSelected 
                ? Color(0xFFFFB800)
                : slotInfo.isOccupied 
                    ? Colors.grey[300]!
                    : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected ? [
            BoxShadow(
              color: Color(0xFFFFB800).withOpacity(0.3),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ] : slotInfo.isOccupied ? null : [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: slotInfo.isOccupied
            ? Center(
                child: Icon(
                  Icons.directions_car,
                  color: Color(0xFFFFB800),
                  size: 28,
                ),
              )
            : Stack(
                children: [
                  if (isSelected)
                    Center(
                      child: Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  if (slotInfo.isElectric && !isSelected)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Icon(
                          Icons.electric_bolt,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

// Enhanced custom painter for dashed line representing road
class EnhancedDashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Color(0xFFFFB800)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    const dashWidth = 10.0;
    const dashSpace = 6.0;
    double startY = 0;

    // Draw vertical dashed line in the center
    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashWidth),
        paint,
      );
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// Data model for parking slot information
class ParkingSlotInfo {
  final bool isOccupied;
  final bool isElectric;
  
  ParkingSlotInfo({
    required this.isOccupied, 
    required this.isElectric,
  });
}
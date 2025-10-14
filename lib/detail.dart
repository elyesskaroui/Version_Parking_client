import 'dart:math';
import 'package:flutter/material.dart';
import 'package:openstreetmap/select.dart';

class ParkingDetailScreen extends StatefulWidget {
  @override
  _ParkingDetailScreenState createState() => _ParkingDetailScreenState();
}

class _ParkingDetailScreenState extends State<ParkingDetailScreen> {
  DateTime selectedDate = DateTime.now();
  TimeOfDay startTime = TimeOfDay.now();
  TimeOfDay? endTime;
  double duration = 4.0; // Duration in hours
  double pricePerHour = 5.0;

  @override
  void initState() {
    super.initState();
    // Set initial end time based on start time + duration
    _updateEndTime();
  }

  void _updateEndTime() {
    final startDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      startTime.hour,
      startTime.minute,
    );
    final endDateTime = startDateTime.add(Duration(
      hours: duration.floor(),
      minutes: ((duration % 1) * 60).round(),
    ));
    endTime = TimeOfDay(hour: endDateTime.hour, minute: endDateTime.minute);
  }

  void _updateDuration() {
    if (endTime != null) {
      final startMinutes = startTime.hour * 60 + startTime.minute;
      final endMinutes = endTime!.hour * 60 + endTime!.minute;
      var diffMinutes = endMinutes - startMinutes;
      
      // Handle next day scenario
      if (diffMinutes < 0) {
        diffMinutes += 24 * 60;
      }
      
      setState(() {
        duration = diffMinutes / 60.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Book parking detail',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Selection Section
            Text(
              'Select date',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 16),
            _buildDatePicker(),
            
            SizedBox(height: 32),
            
            // Duration Section
            Text(
              'Duration',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 16),
            _buildDurationSlider(),
            
            SizedBox(height: 32),
            
            // Time Selection Section
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Start hour',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8),
                      _buildTimeSelector(true),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'End hour',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8),
                      _buildTimeSelector(false),
                    ],
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 32),
            
            // Price Section
            Container(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Price',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        '\$${pricePerHour.toStringAsFixed(2)}/1 hour',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.amber[700],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total price',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        '\$${(duration * pricePerHour).toStringAsFixed(2)}/${duration.toStringAsFixed(duration % 1 == 0 ? 0 : 1)} hours',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.amber[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 40),
            
            // Continue Button
            Container(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  _handleContinue();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber[700],
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Continue',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Month/Year header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left, color: Colors.grey[600]),
                onPressed: () {
                  setState(() {
                    selectedDate = DateTime(
                      selectedDate.year,
                      selectedDate.month - 1,
                    );
                  });
                },
              ),
              Text(
                '${_getMonthName(selectedDate.month)} ${selectedDate.year}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right, color: Colors.grey[600]),
                onPressed: () {
                  setState(() {
                    selectedDate = DateTime(
                      selectedDate.year,
                      selectedDate.month + 1,
                    );
                  });
                },
              ),
            ],
          ),
          SizedBox(height: 16),
          _buildCalendar(),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    const daysOfWeek = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    
    return Column(
      children: [
        // Days of week header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: daysOfWeek.map((day) => 
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              child: Text(
                day,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
            )
          ).toList(),
        ),
        SizedBox(height: 8),
        // Calendar days
        ...List.generate(6, (weekIndex) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (dayIndex) {
              final date = _getDateForCalendarPosition(weekIndex, dayIndex);
              final isCurrentMonth = date.month == selectedDate.month;
              final isSelected = date.day == selectedDate.day && 
                               date.month == selectedDate.month && 
                               date.year == selectedDate.year;
              final isToday = date.day == DateTime.now().day && 
                            date.month == DateTime.now().month && 
                            date.year == DateTime.now().year;
              
              return GestureDetector(
                onTap: isCurrentMonth ? () {
                  setState(() {
                    selectedDate = date;
                    _updateEndTime();
                  });
                } : null,
                child: Container(
                  width: 32,
                  height: 32,
                  margin: EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.amber[700] : Colors.transparent,
                    shape: BoxShape.circle,
                    border: isToday && !isSelected ? 
                      Border.all(color: Colors.amber[700]!, width: 1) : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? Colors.white :
                             isCurrentMonth ? Colors.black87 : Colors.grey[400],
                    ),
                  ),
                ),
              );
            }),
          );
        }),
      ],
    );
  }

  Widget _buildDurationSlider() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.amber[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${duration.toStringAsFixed(duration % 1 == 0 ? 0 : 1)} Hours',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.amber[800],
            ),
          ),
        ),
        SizedBox(height: 16),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Colors.amber[700],
            inactiveTrackColor: Colors.grey[300],
            thumbColor: Colors.amber[700],
            overlayColor: Colors.amber[100],
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
            value: duration,
            min: 0.5,
            max: 24.0,
            divisions: 47, // 0.5 hour increments
            onChanged: (value) {
              setState(() {
                duration = value;
                _updateEndTime();
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSelector(bool isStartTime) {
    final time = isStartTime ? startTime : endTime;
    
    return GestureDetector(
      onTap: () => _showModernTimePicker(isStartTime),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              time != null ? 
                '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}' : 
                '--:--',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            Icon(Icons.access_time, color: Colors.grey[600], size: 20),
          ],
        ),
      ),
    );
  }

  void _showModernTimePicker(bool isStartTime) {
    final currentTime = isStartTime ? startTime : (endTime ?? startTime);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ModernTimePickerDialog(
        initialTime: currentTime,
        onTimeSelected: (selectedTime) {
          setState(() {
            if (isStartTime) {
              startTime = selectedTime;
              _updateEndTime();
            } else {
              endTime = selectedTime;
              _updateDuration();
            }
          });
        },
      ),
    );
  }

  void _handleContinue() {
    final bookingData = {
      'date': selectedDate,
      'startTime': startTime,
      'endTime': endTime,
      'duration': duration,
      'totalPrice': duration * pricePerHour,
    };
    
    // Navigate to SelectParkingSlotScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SelectParkingSlotScreen(bookingData: bookingData),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month];
  }

  DateTime _getDateForCalendarPosition(int week, int day) {
    final firstDayOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
    final firstDayWeekday = firstDayOfMonth.weekday % 7; // Sunday = 0
    final dayOffset = week * 7 + day - firstDayWeekday;
    return firstDayOfMonth.add(Duration(days: dayOffset));
  }
}

// Modern Time Picker Dialog
class ModernTimePickerDialog extends StatefulWidget {
  final TimeOfDay initialTime;
  final Function(TimeOfDay) onTimeSelected;

  const ModernTimePickerDialog({
    Key? key,
    required this.initialTime,
    required this.onTimeSelected,
  }) : super(key: key);

  @override
  _ModernTimePickerDialogState createState() => _ModernTimePickerDialogState();
}

class _ModernTimePickerDialogState extends State<ModernTimePickerDialog> {
  late int selectedHour;
  late int selectedMinute;
  bool isSelectingHour = true;
  bool showInputMode = false;

  @override
  void initState() {
    super.initState();
    selectedHour = widget.initialTime.hour;
    selectedMinute = widget.initialTime.minute;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
      backgroundColor: Colors.white,
      child: Container(
        width: 320,
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SELECT TIME',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(height: 24),
            
            // Digital time display
            _buildTimeDisplay(),
            
            SizedBox(height: 24),
            
            // Clock or Input View
            Container(
              height: showInputMode ? 200 : 280,
              child: showInputMode ? _buildInputView() : _buildClockView(),
            ),
            
            SizedBox(height: 24),
            
            // Bottom buttons
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    showInputMode ? Icons.access_time : Icons.keyboard,
                    color: Colors.grey[600],
                  ),
                  onPressed: () {
                    setState(() {
                      showInputMode = !showInputMode;
                    });
                  },
                ),
                Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'CANCEL',
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    widget.onTimeSelected(TimeOfDay(hour: selectedHour, minute: selectedMinute));
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    'OK',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeDisplay() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              isSelectingHour = true;
            });
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelectingHour ? Colors.orange : Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              selectedHour.toString().padLeft(2, '0'),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w300,
                color: isSelectingHour ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            ':',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w300,
              color: Colors.black87,
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            setState(() {
              isSelectingHour = false;
            });
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: !isSelectingHour ? Colors.orange : Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              selectedMinute.toString().padLeft(2, '0'),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w300,
                color: !isSelectingHour ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClockView() {
    return Center(
      child: GestureDetector(
        onPanUpdate: (details) {
          _handleClockTouch(details.localPosition);
        },
        onTapDown: (details) {
          _handleClockTouch(details.localPosition);
        },
        child: Container(
          width: 240,
          height: 240,
          child: CustomPaint(
            painter: ModernClockPainter(
              hour: selectedHour,
              minute: selectedMinute,
              isSelectingHour: isSelectingHour,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'ENTER TIME',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Hour input
              Column(
                children: [
                  Container(
                    width: 60,
                    child: TextFormField(
                      initialValue: selectedHour.toString().padLeft(2, '0'),
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.orange, width: 2),
                        ),
                        contentPadding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      onChanged: (value) {
                        final hour = int.tryParse(value) ?? 0;
                        if (hour >= 0 && hour <= 23) {
                          setState(() {
                            selectedHour = hour;
                          });
                        }
                      },
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Hour',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  ':',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
              // Minute input
              Column(
                children: [
                  Container(
                    width: 60,
                    child: TextFormField(
                      initialValue: selectedMinute.toString().padLeft(2, '0'),
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.orange, width: 2),
                        ),
                        contentPadding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      onChanged: (value) {
                        final minute = int.tryParse(value) ?? 0;
                        if (minute >= 0 && minute <= 59) {
                          setState(() {
                            selectedMinute = minute;
                          });
                        }
                      },
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Minute',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleClockTouch(Offset position) {
    final center = Offset(120, 120); // Half of 240x240
    final offset = position - center;
    
    // Calculate angle (0 degrees = 12 o'clock)
    final angle = (atan2(offset.dy, offset.dx) * 180 / pi + 90) % 360;
    final distance = sqrt(offset.dx * offset.dx + offset.dy * offset.dy);
    
    if (isSelectingHour) {
      // Hour selection (inner circle for 12-hour format)
      var hour = ((angle / 30).round() % 12);
      if (hour == 0) hour = 12;
      
      // Convert to 24-hour format if needed
      if (distance < 60 && selectedHour >= 12) {
        // Inner circle, keep PM time
        hour = hour == 12 ? 12 : hour + 12;
      } else if (distance >= 60 && selectedHour < 12) {
        // Outer circle, keep AM time
        hour = hour == 12 ? 0 : hour;
      } else if (distance >= 60) {
        // Outer circle, PM time
        hour = hour == 12 ? 12 : hour + 12;
      } else {
        // Inner circle, AM time
        hour = hour == 12 ? 0 : hour;
      }
      
      setState(() {
        selectedHour = hour;
      });
    } else {
      // Minute selection
      final minute = ((angle / 6).round() % 60);
      setState(() {
        selectedMinute = minute;
      });
    }
  }
}

// Modern Clock Painter
class ModernClockPainter extends CustomPainter {
  final int hour;
  final int minute;
  final bool isSelectingHour;

  ModernClockPainter({
    required this.hour,
    required this.minute,
    required this.isSelectingHour,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw clock face background
    final facePaint = Paint()
      ..color = Colors.grey[50]!
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, facePaint);

    // Draw outer border
    final borderPaint = Paint()
      ..color = Colors.grey[200]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, radius, borderPaint);

    if (isSelectingHour) {
      _drawHourClock(canvas, center, radius);
    } else {
      _drawMinuteClock(canvas, center, radius);
    }
  }

  void _drawHourClock(Canvas canvas, Offset center, double radius) {
    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    // Draw hour numbers (1-12 on outer circle)
    for (int i = 1; i <= 12; i++) {
      final angle = (i * 30 - 90) * pi / 180;
      final x = center.dx + (radius - 30) * cos(angle);
      final y = center.dy + (radius - 30) * sin(angle);

      final isSelected = (hour % 12 == 0 ? 12 : hour % 12) == i;

      // Draw hour circle
      if (isSelected) {
        final circlePaint = Paint()
          ..color = Colors.orange
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(x, y), 20, circlePaint);
      }

      textPainter.text = TextSpan(
        text: i.toString(),
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }

    // Draw hour hand
    final hourAngle = (((hour % 12) * 30) - 90) * pi / 180;
    final hourHandEnd = Offset(
      center.dx + (radius - 80) * cos(hourAngle),
      center.dy + (radius - 80) * sin(hourAngle),
    );

    final hourHandPaint = Paint()
      ..color = Colors.orange
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(center, hourHandEnd, hourHandPaint);

    // Draw center dot
    final centerPaint = Paint()
      ..color = Colors.orange
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 6, centerPaint);
  }

  void _drawMinuteClock(Canvas canvas, Offset center, double radius) {
    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    // Draw minute numbers (every 5 minutes)
    for (int i = 0; i < 60; i += 5) {
      final angle = (i * 6 - 90) * pi / 180;
      final x = center.dx + (radius - 30) * cos(angle);
      final y = center.dy + (radius - 30) * sin(angle);

      final isSelected = minute == i;

      // Draw minute circle
      if (isSelected) {
        final circlePaint = Paint()
          ..color = Colors.orange
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(x, y), 18, circlePaint);
      }

      textPainter.text = TextSpan(
        text: i.toString().padLeft(2, '0'),
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }

    // Draw minute markers (small dots for non-5-minute marks)
    for (int i = 0; i < 60; i++) {
      if (i % 5 != 0) {
        final angle = (i * 6 - 90) * pi / 180;
        final x = center.dx + (radius - 15) * cos(angle);
        final y = center.dy + (radius - 15) * sin(angle);

        final dotPaint = Paint()
          ..color = Colors.grey[400]!
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(x, y), 2, dotPaint);
      }
    }

    // Draw minute hand
    final minuteAngle = (minute * 6 - 90) * pi / 180;
    final minuteHandEnd = Offset(
      center.dx + (radius - 50) * cos(minuteAngle),
      center.dy + (radius - 50) * sin(minuteAngle),
    );

    final minuteHandPaint = Paint()
      ..color = Colors.orange
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(center, minuteHandEnd, minuteHandPaint);

    // Draw center dot
    final centerPaint = Paint()
      ..color = Colors.orange
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 6, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

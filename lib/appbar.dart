import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:openstreetmap/Profil.dart';
import 'package:openstreetmap/main.dart';
import 'package:openstreetmap/TimerScreen.dart';
import 'Tichket.dart';

class CustomAppBar extends StatefulWidget {
  const CustomAppBar({super.key});

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();
}

class _CustomAppBarState extends State<CustomAppBar> {
  int _selectedIndex = 0;

  final List<NavItem> _navItems = [
    NavItem(icon: Icons.location_on, label: 'Location'),
    NavItem(icon: Icons.timer, label: 'Timer'),
    NavItem(icon: Icons.confirmation_number, label: 'Ticket'),
    NavItem(icon: Icons.person_outline, label: 'Profile'),
  ];

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const MapScreen(),
      const TimerScreen(
        parkingName: 'Parking Session',
        pricePerHour: 1.0,
        vehicleName: 'Your Vehicle',
      ),
      Tichket(
        ticketId: 'TKT-${DateTime.now().millisecondsSinceEpoch}',
        parkingZone: 'Zone A - Downtown Parking',
        vehicleNumber: 'TN 1234 ABC',
        startTime: DateTime.now(),
        durationMinutes: 60,
      ),
      const ProfileScreen(profilData: 'Profile'),
    ];
  }

  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      HapticFeedback.lightImpact();
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_navItems.length, (index) {
                return _NavBarItem(
                  item: _navItems[index],
                  isSelected: _selectedIndex == index,
                  onTap: () => _onItemTapped(index),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          splashColor: const Color(0xFFFFB800).withOpacity(0.1),
          highlightColor: const Color(0xFFFFB800).withOpacity(0.05),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: isSelected 
                  ? const Color(0xFFFFB800).withOpacity(0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Indicateur supérieur
                TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  tween: Tween(begin: 0.0, end: isSelected ? 1.0 : 0.0),
                  builder: (context, value, child) {
                    return Container(
                      height: 2,
                      width: 16 * value,
                      margin: const EdgeInsets.only(bottom: 4),
                      decoration: BoxDecoration(
                        color: Color.lerp(
                          Colors.transparent,
                          const Color(0xFFFFB800),
                          value,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  },
                ),
                
                // Icône sans badge
                TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  tween: Tween(begin: 1.0, end: isSelected ? 1.1 : 1.0),
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: Icon(
                        item.icon,
                        size: 22,
                        color: isSelected 
                            ? const Color(0xFFFFB800) 
                            : Colors.grey.shade600,
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 4),
                
                // Label avec animation fluide
                TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  tween: Tween(begin: 0.0, end: isSelected ? 1.0 : 0.0),
                  builder: (context, value, child) {
                    return Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 9.5 + (0.5 * value),
                        fontWeight: FontWeight.lerp(
                          FontWeight.w500,
                          FontWeight.w600,
                          value,
                        ),
                        color: Color.lerp(
                          Colors.grey.shade600,
                          const Color(0xFFFFB800),
                          value,
                        ),
                        letterSpacing: 0.3,
                        height: 1.2,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NavItem {
  final IconData icon;
  final String label;

  NavItem({
    required this.icon, 
    required this.label,
  });
}
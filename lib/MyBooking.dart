import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';

class BookingScreen extends StatefulWidget {
  final dynamic bookingData;
  
  const BookingScreen({Key? key, this.bookingData}) : super(key: key);
  
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isLoading = false;

  // Enhanced color scheme
  static const Color primaryOrange = Color(0xFFFFB800);
  static const Color secondaryOrange = Color(0xFFFF9500);
  static const Color accentOrange = Color(0xFFFFD700);
  static const Color darkGray = Color(0xFF2C2C2E);
  static const Color mediumGray = Color(0xFF8E8E93);
  static const Color lightGray = Color(0xFFF2F2F7);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color successGreen = Color(0xFF34C759);
  static const Color errorRed = Color(0xFFFF3B30);

  // Sample data with enhanced structure
  final List<BookingItem> ongoingBookings = [
    BookingItem(
      id: '1',
      title: 'Habib Bourgiguiba Parking',
      address: '123 Habib Bourgiguiba ,Tunis',
      date: DateTime.now(),
      rating: 4.8,
      pricePerHour: 5,
      duration: 2,
      status: BookingStatus.active,
      imageUrl: 'assets/images/parking1.jpg',
      timeRemaining: const Duration(hours: 0, minutes: 59, seconds: 5),
      slotNumber: 'A-5',
    ),
  ];

  final List<BookingItem> paidBookings = [
    BookingItem(
      id: '2',
      title: 'LE PARKING DU LAC',
      address: 'R6MC+944, Tunisn',
      date: DateTime.now().add(const Duration(days: 2)),
      rating: 4.2,
      pricePerHour: 12,
      duration: 3,
      status: BookingStatus.paid,
      imageUrl: 'assets/images/parking2.jpg',
      slotNumber: 'B-08',
    ),
    BookingItem(
      id: '5',
      title: 'Parking Marsa Beach',
      address: '13 Rue Mongi Slim, Marsa 2078',
      date: DateTime.now().add(const Duration(days: 2)),
      rating: 4.2,
      
      pricePerHour: 8,
      duration: 3,
      status: BookingStatus.paid,
      imageUrl: 'assets/images/parking5.jpg',
      timeRemaining: const Duration(hours: 2, minutes: 30, seconds: 15),
      slotNumber: 'B-22',
    ),
  ];

  final List<BookingItem> historyBookings = [
    BookingItem(
      id: '3',
      title: 'Habib Bourgiguiba Parking',
      address: '123 Habib Bourgiguiba ,Tunis',
      date: DateTime.now().subtract(const Duration(days: 3)),
      rating: 4.9,
      pricePerHour: 18,
      duration: 4,
      status: BookingStatus.completed,
      imageUrl: 'assets/images/parking3.jpg',
      slotNumber: 'A-5',
    ),
    BookingItem(
      id: '4',
      title: 'Central Park Plaza',
      address: '789 Park Avenue, New York',
      date: DateTime.now().subtract(const Duration(days: 7)),
      rating: 4.5,
      pricePerHour: 15,
      duration: 2,
      status: BookingStatus.completed,
      imageUrl: 'assets/images/parking4.jpg',
      slotNumber: 'D-31',
    ),
    BookingItem(
      id: '6',
      title: 'Parking Sidi Bou',
      address: 'Av. Sidi Dhrif, Carthage',
      date: DateTime.now().subtract(const Duration(days: 5)),
      rating: 4.3,
      pricePerHour: 10,
      duration: 2,
      status: BookingStatus.completed,
      imageUrl: 'assets/images/parking6.jpg',
      slotNumber: 'E-12',
    ),
    BookingItem(
      id: '7',
      title: 'Parking Carthage City 2',
      address: 'Carthage, Tunis',
      date: DateTime.now().subtract(const Duration(days: 10)),
      rating: 4.7,
      pricePerHour: 12,
      duration: 4,
      status: BookingStatus.completed,
      imageUrl: 'assets/images/parking7.jpg',
      slotNumber: 'F-05',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGray,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOngoingTab(),
                _buildHistoryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: cardBackground,
      elevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      title: const Text(
        'My Bookings',
        style: TextStyle(
          color: darkGray,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: lightGray,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: darkGray, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: lightGray,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined, color: darkGray, size: 20),
            onPressed: () {/* Handle notifications */},
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: cardBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicatorColor: primaryOrange,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: darkGray,
        unselectedLabelColor: mediumGray,
        labelStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.3,
        ),
        tabs: const [
          Tab(text: 'Active & Upcoming'),
          Tab(text: 'History'),
        ],
      ),
    );
  }

  Widget _buildOngoingTab() {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: primaryOrange,
      child: CustomScrollView(
        slivers: [
          if (ongoingBookings.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: successGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'LIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Active Now',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: darkGray,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: _buildEnhancedBookingCard(ongoingBookings[index]),
                ),
                childCount: ongoingBookings.length,
              ),
            ),
          ],
          if (paidBookings.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: primaryOrange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'PAID',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Upcoming',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: darkGray,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: _buildEnhancedBookingCard(paidBookings[index]),
                ),
                childCount: paidBookings.length,
              ),
            ),
          ],
          if (ongoingBookings.isEmpty && paidBookings.isEmpty)
            SliverFillRemaining(
              child: _buildEmptyState('No active bookings', 
                'Your upcoming parking reservations will appear here'),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: primaryOrange,
      child: CustomScrollView(
        slivers: [
          if (historyBookings.isNotEmpty)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: EdgeInsets.fromLTRB(20, index == 0 ? 24 : 0, 20, 16),
                  child: _buildEnhancedBookingCard(historyBookings[index]),
                ),
                childCount: historyBookings.length,
              ),
            )
          else
            SliverFillRemaining(
              child: _buildEmptyState('No booking history', 
                'Your completed parking sessions will be shown here'),
            ),
        ],
      ),
    );
  }

  Widget _buildEnhancedBookingCard(BookingItem booking) {
    return Container(
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // Status indicator bar
            Container(
              height: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _getStatusGradient(booking.status),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildEnhancedImage(booking),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildEnhancedBookingInfo(booking),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildEnhancedActionButtons(booking),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedImage(BookingItem booking) {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryOrange.withOpacity(0.1),
            secondaryOrange.withOpacity(0.05),
          ],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Image.asset(
              booking.imageUrl,
              fit: BoxFit.cover,
              width: 90,
              height: 90,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [primaryOrange.withOpacity(0.2), secondaryOrange.withOpacity(0.1)],
                    ),
                  ),
                  child: const Icon(
                    Icons.local_parking_rounded,
                    color: primaryOrange,
                    size: 36,
                  ),
                );
              },
            ),
            if (booking.status == BookingStatus.active)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: successGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'LIVE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedBookingInfo(BookingItem booking) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                booking.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: darkGray,
                  letterSpacing: -0.3,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (booking.slotNumber != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: lightGray,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  booking.slotNumber!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: mediumGray,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(
              Icons.location_on_rounded,
              color: mediumGray,
              size: 14,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                booking.address,
                style: const TextStyle(
                  fontSize: 14,
                  color: mediumGray,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.access_time_rounded,
              color: mediumGray,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              _formatDate(booking.date),
              style: const TextStyle(
                fontSize: 14,
                color: mediumGray,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (booking.timeRemaining != null && booking.status == BookingStatus.active) ...[
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${booking.timeRemaining!.inHours}h ${booking.timeRemaining!.inMinutes % 60}m left',
                  style: const TextStyle(
                    fontSize: 12,
                    color: successGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Row(
              children: [
                Icon(
                  Icons.star_rounded,
                  color: accentOrange,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  booking.rating.toString(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: darkGray,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryOrange, secondaryOrange],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '\$${booking.pricePerHour * booking.duration} • ${booking.duration}h',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

 Widget _buildEnhancedActionButtons(BookingItem booking) {
  switch (booking.status) {
    case BookingStatus.active:
      return Row(
        children: [
          Expanded(
            child: _buildActionButton(
              'View Timer',
              Icons.timer_outlined,
              isOutlined: true,
              onPressed: () => _showTimer(booking),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionButton(
              'View Ticket',
              Icons.confirmation_number_outlined,
              gradient: const LinearGradient(colors: [primaryOrange, secondaryOrange]),
              onPressed: () => _viewTicket(booking),
            ),
          ),
        ],
      );
    case BookingStatus.paid:
      // Special case for Parking Marsa Beach - show Cancel instead of View Timer
      if (booking.title == 'Parking Marsa Beach') {
        return Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'Cancel',
                Icons.cancel_outlined,
                isOutlined: true,
                color: errorRed,
                onPressed: () => _cancelBooking(booking),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                'View Ticket',
                Icons.confirmation_number_outlined,
                gradient: const LinearGradient(colors: [primaryOrange, secondaryOrange]),
                onPressed: () => _viewTicket(booking),
              ),
            ),
          ],
        );
      } else {
        // Default behavior for other paid bookings
        return Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'Cancel',
                Icons.cancel_outlined,
                isOutlined: true,
                color: errorRed,
                onPressed: () => _cancelBooking(booking),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                'View Ticket',
                Icons.confirmation_number_outlined,
                gradient: const LinearGradient(colors: [primaryOrange, secondaryOrange]),
                onPressed: () => _viewTicket(booking),
              ),
            ),
          ],
        );
      }
    case BookingStatus.completed:
      return Row(
        children: [
          Expanded(
            child: _buildActionButton(
              'Rate Experience',
              Icons.star_outline_rounded,
              isOutlined: true,
              onPressed: () => _giveRating(booking),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionButton(
              'View Receipt',
              Icons.receipt_long_outlined,
              gradient: const LinearGradient(colors: [primaryOrange, secondaryOrange]),
              onPressed: () => _viewTicket(booking),
            ),
          ),
        ],
      );
  }
}

  Widget _buildActionButton(
    String text,
    IconData icon, {
    bool isOutlined = false,
    Gradient? gradient,
    Color? color,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 48,
      child: isOutlined
          ? OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 16),
              label: Text(text),
              style: OutlinedButton.styleFrom(
                foregroundColor: color ?? primaryOrange,
                side: BorderSide(color: color ?? primaryOrange, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            )
          : Container(
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: (gradient?.colors.first ?? primaryOrange).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 16),
                label: Text(text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryOrange.withOpacity(0.1), secondaryOrange.withOpacity(0.05)],
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Icon(
                Icons.local_parking_rounded,
                size: 60,
                color: primaryOrange.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                color: darkGray,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: mediumGray,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _getStatusGradient(BookingStatus status) {
    switch (status) {
      case BookingStatus.active:
        return [successGreen, successGreen.withOpacity(0.7)];
      case BookingStatus.paid:
        return [primaryOrange, secondaryOrange];
      case BookingStatus.completed:
        return [mediumGray, mediumGray.withOpacity(0.5)];
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Tomorrow';
    } else if (difference.inDays == -1) {
      return 'Yesterday';
    } else if (difference.inDays < 0) {
      return '${difference.inDays.abs()} days ago';
    } else {
      return 'In ${difference.inDays} days';
    }
  }

  String _getMonthName(int month) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month];
  }

  Future<void> _handleRefresh() async {
    setState(() => isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => isLoading = false);
  }

  void _showTimer(BookingItem booking) {
    HapticFeedback.selectionClick();
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => TimerDialog(booking: booking),
    );
  }

  void _trackCar(BookingItem booking) {
    HapticFeedback.selectionClick();
    Navigator.pop(context); // Close the timer dialog first
    print('Track car for booking: ${booking.id}');
    // Here you can navigate to a map screen or show car location
  }

  void _viewTicket(BookingItem booking) {
    HapticFeedback.selectionClick();
    print('View ticket for booking: ${booking.id}');
  }

 void _cancelBooking(BookingItem booking) {
  HapticFeedback.selectionClick();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6,
        minHeight: MediaQuery.of(context).size.height * 0.4,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 16, bottom: 24),
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: lightGray,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Icon(
                Icons.warning_rounded,
                size: 60,
                color: errorRed,
              ),
              const SizedBox(height: 20),
              const Text(
                'Cancel Booking?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: darkGray,
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Are you sure you want to cancel your parking reservation?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: mediumGray,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 32),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: errorRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  '⚠️ Only 80% refund available according to our cancellation policy',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: errorRed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        'Keep Booking',
                        Icons.close_rounded,
                        isOutlined: true,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildActionButton(
                        'Yes, Cancel',
                        Icons.check_rounded,
                        gradient: LinearGradient(colors: [errorRed, errorRed.withOpacity(0.8)]),
                        onPressed: () {
                          Navigator.pop(context);
                          _confirmCancelBooking(booking);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  void _confirmCancelBooking(BookingItem booking) {
    setState(() {
      paidBookings.removeWhere((b) => b.id == booking.id);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            const SizedBox(width: 12),
            const Text(
              'Booking cancelled successfully',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        backgroundColor: successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _giveRating(BookingItem booking) {
    HapticFeedback.selectionClick();
    int selectedRating = booking.rating.floor();
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, lightGray.withOpacity(0.5)],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryOrange, secondaryOrange],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.star_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Rate Your Experience',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: darkGray,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  booking.title,
                  style: const TextStyle(
                    fontSize: 16,
                    color: mediumGray,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () {
                        setDialogState(() {
                          selectedRating = index + 1;
                        });
                        HapticFeedback.lightImpact();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          Icons.star_rounded,
                          color: index < selectedRating
                              ? accentOrange
                              : lightGray,
                          size: 36,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        'Cancel',
                        Icons.close_rounded,
                        isOutlined: true,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildActionButton(
                        'Submit',
                        Icons.send_rounded,
                        gradient: const LinearGradient(colors: [primaryOrange, secondaryOrange]),
                        onPressed: () {
                          Navigator.pop(context);
                          _submitRating(booking, selectedRating);
                        },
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

  void _submitRating(BookingItem booking, int rating) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.thumb_up_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              'Thank you for your $rating★ rating!',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        backgroundColor: successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}

// Professional Timer Dialog Widget with Advanced Animations
class TimerDialog extends StatefulWidget {
  final BookingItem booking;

  const TimerDialog({Key? key, required this.booking, required String parkingName, required double pricePerHour, required String vehicleName, required bool autoStart}) : super(key: key);

  @override
  State<TimerDialog> createState() => _TimerDialogState();
}

class _TimerDialogState extends State<TimerDialog>
    with TickerProviderStateMixin {
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isRunning = false;
  
  // Animation Controllers
  late AnimationController _pulseController;
  late AnimationController _rotationController;
  late AnimationController _scaleController;
  late AnimationController _glowController;
  
  // Animations
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  // Professional Colors
  static const Color primaryOrange = Color(0xFFFFB800);
  static const Color secondaryOrange = Color(0xFFFF9500);
  static const Color accentGold = Color(0xFFFFD700);
  static const Color darkNavy = Color(0xFF1A1A2E);
  static const Color glassWhite = Color(0xFFFFFFFF);

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    // Pulse animation for active state
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Rotation animation for the outer ring
    _rotationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.linear),
    );

    // Scale animation for button interactions
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );

    // Glow animation for professional effect
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _rotationController.dispose();
    _scaleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _startStopwatch() {
    setState(() {
      _isRunning = true;
    });

    // Start animations
    _pulseController.repeat(reverse: true);
    _rotationController.repeat();
    _glowController.repeat(reverse: true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsedSeconds++;
      });
    });

    HapticFeedback.mediumImpact();
  }

  void _stopStopwatch() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });

    // Stop animations
    _pulseController.stop();
    _rotationController.stop();
    _glowController.stop();

    HapticFeedback.lightImpact();
  }

  void _resetStopwatch() {
    _timer?.cancel();
    setState(() {
      _elapsedSeconds = 0;
      _isRunning = false;
    });

    // Reset animations
    _pulseController.reset();
    _rotationController.reset();
    _glowController.reset();

    HapticFeedback.selectionClick();
  }

  String _formatTime(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Widget _buildProfessionalButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
    bool isPrimary = false,
    bool isDestructive = false,
  }) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              gradient: isPrimary
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [primaryOrange, secondaryOrange],
                    )
                  : isDestructive
                      ? LinearGradient(
                          colors: [Colors.red.shade400, Colors.red.shade600],
                        )
                      : null,
              color: !isPrimary && !isDestructive ? Colors.white.withOpacity(0.1) : null,
              borderRadius: BorderRadius.circular(16),
              border: !isPrimary
                  ? Border.all(color: Colors.white.withOpacity(0.3), width: 1)
                  : null,
              boxShadow: isPrimary
                  ? [
                      BoxShadow(
                        color: primaryOrange.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: primaryOrange.withOpacity(0.2),
                        blurRadius: 40,
                        offset: const Offset(0, 16),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: ElevatedButton.icon(
              onPressed: () {
                _scaleController.forward().then((_) {
                  _scaleController.reverse();
                });
                onPressed();
              },
              icon: Icon(icon, size: 18),
              label: Text(text),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Professional Timer Display
            Container(
              width: 320,
              height: 320,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Animated outer glow ring
                  AnimatedBuilder(
                    animation: _glowAnimation,
                    builder: (context, child) {
                      return Container(
                        width: 320,
                        height: 320,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: _isRunning
                              ? [
                                  BoxShadow(
                                    color: primaryOrange.withOpacity(_glowAnimation.value * 0.3),
                                    blurRadius: 40,
                                    spreadRadius: 10,
                                  ),
                                  BoxShadow(
                                    color: accentGold.withOpacity(_glowAnimation.value * 0.2),
                                    blurRadius: 60,
                                    spreadRadius: 20,
                                  ),
                                ]
                              : [],
                        ),
                      );
                    },
                  ),
                  
                  // Rotating decorative ring (outermost)
                  AnimatedBuilder(
                    animation: _rotationAnimation,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _rotationAnimation.value * 2 * 3.14159,
                        child: SizedBox(
                          width: 310,
                          height: 310,
                          child: CircularProgressIndicator(
                            value: null, // Indeterminate for continuous rotation effect
                            strokeWidth: 2,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _isRunning 
                                ? primaryOrange.withOpacity(0.3)
                                : Colors.white.withOpacity(0.1),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  
                  // Main progress circle that fills based on elapsed time
                  SizedBox(
                    width: 290,
                    height: 290,
                    child: CircularProgressIndicator(
                      value: _elapsedSeconds > 0 ? (_elapsedSeconds % 60) / 60.0 : 0.0, // Full circle every minute for better visibility
                      strokeWidth: 8,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _isRunning ? primaryOrange : accentGold,
                      ),
                      strokeCap: StrokeCap.round,
                    ),
                  ),

                  // Glass morphism background
                  Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(0.1),
                          Colors.white.withOpacity(0.05),
                          Colors.black.withOpacity(0.3),
                        ],
                        stops: const [0.0, 0.7, 1.0],
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                  ),

                  // Main content with pulse animation
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _isRunning ? _pulseAnimation.value : 1.0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Animated car icon
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: _isRunning
                                      ? [primaryOrange, secondaryOrange]
                                      : [Colors.grey.shade600, Colors.grey.shade700],
                                ),
                                boxShadow: _isRunning
                                    ? [
                                        BoxShadow(
                                          color: primaryOrange.withOpacity(0.5),
                                          blurRadius: 20,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                              ),
                              child: Icon(
                                Icons.directions_car_rounded,
                                size: 45,
                                color: Colors.white,
                              ),
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // Professional label
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _isRunning ? 'ACTIVE SESSION' : 'PARKING TIMER',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _isRunning ? accentGold : Colors.white70,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Timer display with enhanced styling
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _isRunning 
                                      ? primaryOrange.withOpacity(0.5)
                                      : Colors.white.withOpacity(0.1),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _formatTime(_elapsedSeconds),
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w200,
                                  color: _isRunning ? glassWhite : Colors.white70,
                                  letterSpacing: 4,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Dynamic price display
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    primaryOrange.withOpacity(0.2),
                                    secondaryOrange.withOpacity(0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: primaryOrange.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.attach_money_rounded,
                                    color: accentGold,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${(_elapsedSeconds / 3600 * widget.booking.pricePerHour).toStringAsFixed(2)} DT',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: accentGold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Professional control buttons
            if (!_isRunning && _elapsedSeconds == 0) ...[
              // Initial state - Start button
              _buildProfessionalButton(
                text: 'START TRACKING',
                icon: Icons.play_arrow_rounded,
                onPressed: _startStopwatch,
                isPrimary: true,
              ),
            ] else if (_isRunning) ...[
              // Running state - Stop button
              Row(
                children: [
                  Expanded(
                    child: _buildProfessionalButton(
                      text: 'PAUSE',
                      icon: Icons.pause_rounded,
                      onPressed: _stopStopwatch,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildProfessionalButton(
                      text: 'STOP',
                      icon: Icons.stop_rounded,
                      onPressed: _resetStopwatch,
                      isDestructive: true,
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Paused state - Resume, Reset, Finish options
              Row(
                children: [
                  Expanded(
                    child: _buildProfessionalButton(
                      text: 'RESUME',
                      icon: Icons.play_arrow_rounded,
                      onPressed: _startStopwatch,
                      isPrimary: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildProfessionalButton(
                      text: 'RESET',
                      icon: Icons.refresh_rounded,
                      onPressed: _resetStopwatch,
                    ),
                  ),
                ],
              ),
            ],
            
            const SizedBox(height: 20),
            
            // Close button
            _buildProfessionalButton(
              text: 'CLOSE TIMER',
              icon: Icons.close_rounded,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

// Enhanced Data Models
enum BookingStatus {
  active,
  paid,
  completed,
}

class BookingItem {
  final String id;
  final String title;
  final String address;
  final DateTime date;
  final double rating;
  final int pricePerHour;
  final int duration;
  final BookingStatus status;
  final String imageUrl;
  final Duration? timeRemaining;
  final String? slotNumber;

  BookingItem({
    required this.id,
    required this.title,
    required this.address,
    required this.date,
    required this.rating,
    required this.pricePerHour,
    required this.duration,
    required this.status,
    required this.imageUrl,
    this.timeRemaining,
    this.slotNumber,
  });
}
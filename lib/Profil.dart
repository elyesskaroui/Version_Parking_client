import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  final dynamic profilData;

  const ProfileScreen({Key? key, this.profilData}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String currentPage = 'profile';
  bool isDarkMode = true;

  Color get bgGradient1 => isDarkMode ? Color(0xFF1F2937) : Color(0xFFF3F4F6);
  Color get bgGradient2 => isDarkMode ? Color(0xFF111827) : Color(0xFFE5E7EB);
  Color get bgGradient3 => isDarkMode ? Color(0xFF1F2937) : Color(0xFFF3F4F6);
  Color get containerBg => isDarkMode ? Color(0xFF374151).withOpacity(0.5) : Colors.white.withOpacity(0.9);
  Color get containerBorder => isDarkMode ? Color(0xFF4B5563).withOpacity(0.5) : Color(0xFFD1D5DB);
  Color get textPrimary => isDarkMode ? Colors.white : Color(0xFF111827);
  Color get textSecondary => isDarkMode ? Colors.grey[400]! : Color(0xFF6B7280);
  Color get itemBg => isDarkMode ? Color(0xFF374151).withOpacity(0.3) : Color(0xFFF9FAFB);
  Color get iconBg => isDarkMode ? Color(0xFF4B5563).withOpacity(0.3) : Color(0xFFE5E7EB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              bgGradient1,
              bgGradient2,
              bgGradient3,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: _buildCurrentPage(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () {
              if (currentPage != 'profile') {
                setState(() => currentPage = 'profile');
              }
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: itemBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.arrow_back, color: textPrimary, size: 24),
            ),
          ),
          InkWell(
            onTap: () {
              setState(() {
                isDarkMode = !isDarkMode;
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: itemBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isDarkMode ? Icons.wb_sunny : Icons.nightlight_round,
                color: isDarkMode ? Colors.orange : Colors.indigo,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (currentPage) {
      case 'privacy':
        return _buildPrivacyPage();
      case 'purchase':
        return _buildPurchaseHistoryPage();
      case 'help':
        return _buildHelpSupportPage();
      case 'settings':
        return _buildSettingsPage();
      case 'invite':
        return _buildInviteFriendPage();
      default:
        return _buildProfilePage();
    }
  }

Widget _buildProfilePage() {
  return Column(
    children: [
      SizedBox(height: 20),
      Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFFFF9800), Color(0xFFFF6F00)],
              ),
            ),
            child: Container(
              margin: EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: isDarkMode ? Color(0xFF374151) : Colors.white,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/elyess.jpg',
                  width: 94,
                  height: 94,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFB800), Color(0xFFFFD700)],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.star, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
      SizedBox(height: 16),
      Text(
        'Elyess Karoui',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
      ),
      SizedBox(height: 4),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.email,
            size: 16,
            color: textSecondary,
          ),
          SizedBox(width: 4),
          Text(
            'karouielyess@gmail.com',
            style: TextStyle(
              fontSize: 14,
              color: textSecondary,
            ),
          ),
        ],
      ),
        SizedBox(height: 20),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color.fromARGB(228, 255, 157, 0), Color.fromARGB(228, 255, 157, 0)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Color(0xFFFFB800).withOpacity(0.3),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Center(
                  child: Text(
                    'Upgrade to PRO',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 24),
        _buildMenuItem(Icons.shield, 'Privacy', 'privacy'),
        SizedBox(height: 8),
        _buildMenuItem(Icons.history, 'Purchase History', 'purchase'),
        SizedBox(height: 8),
        _buildMenuItem(Icons.help_outline, 'Help & Support', 'help'),
        SizedBox(height: 8),
        _buildMenuItem(Icons.settings, 'Settings', 'settings'),
        SizedBox(height: 8),
        _buildMenuItem(Icons.person_add, 'Invite a Friend', 'invite'),
        SizedBox(height: 8),
        _buildMenuItem(Icons.logout, 'Logout', 'logout', isLogout: true),
        SizedBox(height: 24),
        _buildFooter(),
        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String label, String page, {bool isLogout = false}) {
    return InkWell(
      onTap: () {
        if (isLogout) {
          // Handle logout
        } else {
          setState(() => currentPage = page);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: itemBg,
          borderRadius: BorderRadius.circular(12),
          border: isLogout ? Border.all(color: Colors.red.withOpacity(0.2)) : null,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isLogout ? Colors.red : (isDarkMode ? Colors.grey[300] : Color(0xFF6B7280)),
                size: 20,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isLogout ? Colors.red : textPrimary,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ),
            if (!isLogout)
              Icon(Icons.chevron_right, color: textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
 /// jhthfibf jlo
  Widget _buildPrivacyPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20),
        Text(
          'Privacy Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        SizedBox(height: 20),
        _buildSettingItem(Icons.lock, 'Change Password', 'Update your password'),
        SizedBox(height: 12),
        _buildSettingItemWithToggle(Icons.visibility, 'Profile Visibility', 'Control who can see your profile', true),
        SizedBox(height: 12),
        _buildSettingItem(Icons.notifications, 'Privacy Notifications', 'Get alerts about privacy changes'),
        SizedBox(height: 12),
        _buildSettingItem(Icons.delete_forever, 'Delete Account', 'Permanently delete your account', isDestructive: true),
        SizedBox(height: 24),
      ],
    );
  }

  Widget _buildPurchaseHistoryPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20),
        Text(
          'Purchase History',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        SizedBox(height: 20),
        _buildPurchaseItem('Premium Parking - 2 hours', 'Sep 15, 2025', '\$10.00'),
        SizedBox(height: 12),
        _buildPurchaseItem('Standard Parking - 4 hours', 'Dec 10, 2025', '\$20.00 '),
        SizedBox(height: 12),
        _buildPurchaseItem('Monthly Pass', 'Dec 1, 2025', '\$150.00 '),
        SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: itemBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.download, color: textPrimary, size: 20),
              SizedBox(width: 8),
              Text(
                'Download Full History',
                style: TextStyle(color: textPrimary, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        SizedBox(height: 24),
      ],
    );
  }

  Widget _buildHelpSupportPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20),
        Text(
          'Help & Support',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        SizedBox(height: 20),
        _buildSettingItem(Icons.email, 'Email Support', 'karouielyess@gmail.com'),
        SizedBox(height: 12),
        _buildSettingItem(Icons.phone, 'Phone Support', '+216 55 448 132'),
        SizedBox(height: 12),
        _buildSettingItem(Icons.chat, 'Live Chat', 'Chat with our team'),
        SizedBox(height: 12),
        _buildSettingItem(Icons.help_outline, 'FAQ', 'Common questions answered'),
        SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSettingsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20),
        Text(
          'Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        SizedBox(height: 20),
        _buildSettingItemWithToggle(Icons.notifications, 'Push Notifications', '', true),
        SizedBox(height: 12),
        _buildSettingItemWithToggle(Icons.email, 'Email Notifications', '', false),
        SizedBox(height: 12),
        _buildSettingItem(Icons.language, 'Language', 'Français'),
        SizedBox(height: 12),
        _buildSettingItem(Icons.info, 'App Version', 'v1.0.0'),
        SizedBox(height: 24),
      ],
    );
  }

  Widget _buildInviteFriendPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20),
        Text(
          'Invite a Friend',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        SizedBox(height: 20),
        Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: itemBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: containerBorder),
          ),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Color(0xFFFF9800).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.person_add, color: Color(0xFFFF9800), size: 32),
              ),
              SizedBox(height: 16),
              Text(
                'Share ParkEasy',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Invite your friends and get 20 TND credit when they sign up!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: textSecondary,
                ),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDarkMode ? Color(0xFF1F2937) : Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'PARKEASY2025',
                  style: TextStyle(
                    color: textPrimary,
                    fontFamily: 'monospace',
                    fontSize: 14,
                  ),
                ),
              ),
              SizedBox(height: 16),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF9800), Color(0xFFFF6F00)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: Text(
                          'Share Invite Code',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: itemBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: containerBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Friends Invited',
                style: TextStyle(color: textSecondary, fontSize: 14),
              ),
              SizedBox(height: 4),
              Text(
                '3',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSettingItem(IconData icon, String title, String subtitle, {bool isDestructive = false}) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: itemBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: isDestructive ? Colors.red : textPrimary, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isDestructive ? Colors.red : textPrimary,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: textSecondary, size: 20),
        ],
      ),
    );
  }

  Widget _buildSettingItemWithToggle(IconData icon, String title, String subtitle, bool value) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: itemBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: textPrimary, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: (val) {},
            activeColor: Color(0xFFFF9800),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseItem(String title, String date, String price) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: itemBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: containerBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Color(0xFFFF9800).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.receipt, color: Color(0xFFFF9800), size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  date,
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          '© 2025 ParkEasy. All rights reserved.',
          style: TextStyle(
            color: textSecondary,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 4),
        Text(
          'Version 1.0.0',
          style: TextStyle(
            color: textSecondary.withOpacity(0.7),
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
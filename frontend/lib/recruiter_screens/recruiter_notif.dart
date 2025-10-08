import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RecruiterNotificationsScreen extends StatefulWidget {
  const RecruiterNotificationsScreen({Key? key}) : super(key: key);

  @override
  State<RecruiterNotificationsScreen> createState() =>
      _RecruiterNotificationsScreenState();
}

class _RecruiterNotificationsScreenState
    extends State<RecruiterNotificationsScreen> {
  int _selectedIndex = 3;
  final Color primaryColor = const Color(0xFF5D9493);
  final Color secondaryColor = const Color(0xFF8CA1A4);
  final Color darkColor = const Color(0xFF21464E);
  final Color lightColor = const Color(0xFFF8F9F9);
  final Color grayColor = const Color(0xFFA1B5B7);

  final List<Map<String, dynamic>> notifications = [
    {
      'icon': Icons.calendar_today,
      'title': 'Interview Scheduled',
      'description':
          'Virtual interview scheduled for Associate Engineer on 10 Oct, 10 AM',
      'time': '2 hours ago',
    },
    {
      'icon': Icons.description_outlined,
      'title': 'Data Analyst Application',
      'description': 'Alice Johnson applied for Data Analyst',
      'time': '5 hours ago',
    },
    {
      'icon': Icons.description_outlined,
      'title': 'Software Engineer Application',
      'description': 'Rahul Sharma applied for Software Engineer',
      'time': '16 hours ago',
    },
    {
      'icon': Icons.access_time,
      'title': 'Reminder',
      'description': 'Interview rounds scheduled tomorrow with shortlisted students',
      'time': '2 days ago',
    },
    {
      'icon': Icons.description_outlined,
      'title': 'Data Analyst Application',
      'description': 'Priya Sharma applied for Data Analyst',
      'time': '3 hours ago',
    },
    {
      'icon': Icons.description_outlined,
      'title': 'Software Engineer Application',
      'description': 'Rahul Sharma applied for Software Engineer',
      'time': '16 hours ago',
    },
    {
      'icon': Icons.access_time,
      'title': 'Reminder',
      'description': 'Interview rounds scheduled tomorrow with shortlisted students',
      'time': '2 days ago',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [secondaryColor, grayColor, primaryColor],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Dynamic Island
                  Container(
                    width: 150,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                    ),
                  ),
                  // Header
                  _buildHeader(),
                  // Title
                  Padding(
                    padding: EdgeInsets.fromLTRB(24, 16, 24, 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Text(
                            'Notifications',
                            style: GoogleFonts.montserrat(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: darkColor,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.notifications,
                            color: darkColor,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Notifications List
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 100),
                      itemCount: notifications.length,
                      itemBuilder: (context, index) =>
                          _buildNotificationCard(notifications[index]),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 20,
            child: _buildFloatingNavBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: darkColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.school,
                  color: lightColor,
                  size: 24,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'CampusNest',
                style: GoogleFonts.montserrat(
                  color: darkColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () => setState(() => _selectedIndex = 4),
            child: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: darkColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  'Sk',
                  style: GoogleFonts.montserrat(
                    color: lightColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    Color iconBgColor;
    Color iconColor;

    // Determine icon colors based on notification type
    if (notification['icon'] == Icons.calendar_today) {
      iconBgColor = primaryColor.withOpacity(0.15);
      iconColor = primaryColor;
    } else if (notification['icon'] == Icons.description_outlined) {
      iconBgColor = Colors.blue.withOpacity(0.15);
      iconColor = Colors.blue.shade700;
    } else {
      iconBgColor = grayColor.withOpacity(0.15);
      iconColor = grayColor;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightColor.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.08),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              notification['icon'],
              color: iconColor,
              size: 24,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification['title'],
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  notification['description'],
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    color: grayColor,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      notification['time'],
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingNavBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 25),
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.2),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildNavItem(Icons.dashboard_outlined, 'Dashboard', 0),
          _buildNavItem(Icons.work_outline, 'Job Drives', 1),
          _buildNavItem(Icons.description_outlined, 'Applications', 2),
          _buildNavItem(Icons.notifications_outlined, 'Notifications', 3),
          _buildNavItem(Icons.person_outline, 'Profile', 4),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 24,
            color: isSelected ? primaryColor : grayColor,
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 10,
              color: isSelected ? primaryColor : grayColor,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const RecruiterDrivesApp());
}

class RecruiterDrivesApp extends StatelessWidget {
  const RecruiterDrivesApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const RecruiterDrivesScreen(),
    );
  }
}

class RecruiterDrivesScreen extends StatefulWidget {
  const RecruiterDrivesScreen({Key? key}) : super(key: key);

  @override
  State<RecruiterDrivesScreen> createState() => _RecruiterDrivesScreenState();
}

class _RecruiterDrivesScreenState extends State<RecruiterDrivesScreen> {
  int _selectedIndex = 1;
  final Color primaryColor = const Color(0xFF5D9493);
  final Color secondaryColor = const Color(0xFF8CA1A4);
  final Color darkColor = const Color(0xFF21464E);
  final Color lightColor = const Color(0xFFF8F9F9);
  final Color grayColor = const Color(0xFFA1B5B7);

  String _selectedFilter = 'All Drives';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> drives = [
    {
      'department': 'COMP DEPT',
      'position': 'Software Engineer',
      'forDate': 'For Students: 5 Oct 2025',
      'applicants': 120,
      'shortlisted': 25,
      'status': 'Live',
    },
    {
      'department': 'IT DEPT',
      'position': 'Software Engineer',
      'forDate': 'For Interview: 12 Oct 2025',
      'applicants': 80,
      'shortlisted': 15,
      'status': 'Live',
    },
    {
      'department': 'COMP DEPT',
      'position': 'Data Analyst',
      'forDate': 'For Interview: 8 Sept 2025',
      'applicants': 60,
      'shortlisted': 10,
      'status': 'Closed',
    },
    {
      'department': 'ETC DEPT',
      'position': 'Project Manager',
      'forDate': 'For Interview: 12 Aug 2025',
      'applicants': 100,
      'shortlisted': 20,
      'status': 'Closed',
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
                  // Search Bar
                  _buildSearchBar(),
                  // Filter Chips
                  _buildFilterChips(),
                  SizedBox(height: 16),
                  // Title
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Current Drives',
                        style: GoogleFonts.montserrat(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: darkColor,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  // Drives List
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 100),
                      itemCount: drives.length,
                      itemBuilder: (context, index) => _buildDriveCard(drives[index]),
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: lightColor.withOpacity(0.95),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: darkColor.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          style: GoogleFonts.montserrat(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search by role, company, or keyword',
            hintStyle: GoogleFonts.montserrat(
              color: grayColor.withOpacity(0.6),
              fontSize: 14,
            ),
            prefixIcon: Icon(Icons.menu, color: grayColor),
            suffixIcon: Icon(Icons.search, color: grayColor),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 15,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All Drives', 'Add Drive', 'Past Drives'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: filters.map((filter) => _buildFilterChip(filter)).toList(),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedFilter = label;
      }),
      child: Container(
        margin: EdgeInsets.only(right: 12),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? lightColor.withOpacity(0.95)
              : lightColor.withOpacity(0.7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? darkColor.withOpacity(0.2) : Colors.transparent,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: darkColor.withOpacity(0.1),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: GoogleFonts.montserrat(
            color: darkColor,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildDriveCard(Map<String, dynamic> drive) {
    final isLive = drive['status'] == 'Live';
    final statusColor = isLive ? Colors.green : grayColor;
    final statusBgColor = isLive
        ? Colors.green.withOpacity(0.15)
        : grayColor.withOpacity(0.15);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: lightColor.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.08),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      drive['department'],
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkColor,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      drive['position'],
                      style: GoogleFonts.montserrat(
                        fontSize: 15,
                        color: darkColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      drive['forDate'],
                      style: GoogleFonts.montserrat(
                        fontSize: 13,
                        color: grayColor,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  drive['status'],
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Applicants: ${drive['applicants']}',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: grayColor,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Shortlisted: ${drive['shortlisted']}',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      color: grayColor,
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
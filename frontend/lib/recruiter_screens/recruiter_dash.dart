import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:frontend/custom_pallete.dart';
import 'package:frontend/recruiter_screens/recruiter_appl.dart';
import 'package:frontend/recruiter_screens/recruiter_drives.dart';
import 'package:frontend/recruiter_screens/recruiter_notif.dart';
import 'package:frontend/recruiter_screens/recruiter_profile.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class RecruiterDashboardScreen extends StatefulWidget {
  const RecruiterDashboardScreen({super.key});

  @override
  State<RecruiterDashboardScreen> createState() =>
      _RecruiterDashboardScreenState();
}

class _RecruiterDashboardScreenState extends State<RecruiterDashboardScreen> {
  bool isLoading = false;
  Map<String, dynamic> dashboardData = {};
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  Future<String> getRole() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role') ?? '';
  }

  Future<void> fetchData() async {
    setState(() => isLoading = true);
    final token = await getToken();
    final role = await getRole();

    if (token.isEmpty) {
      print('No token found');
      setState(() => isLoading = false);
      return;
    }

    final url = Uri.parse('http://localhost:8080/api/v1/dashboard/$role');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          dashboardData = data;
          isLoading = false;
        });
      } else {
        print('Failed to load data: ${response.body}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching data: $e');
      setState(() => isLoading = false);
    }
  }

  // ---------- MAIN DASHBOARD ----------
  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildStatGrid(),
          const SizedBox(height: 20),
          _buildCompanyStats(),
          const SizedBox(height: 20),
          _buildShortlistedCandidates(),
          const SizedBox(height: 20),
          _buildRecentActivities(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CustomPallete.primaryColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.business_center, color: CustomPallete.primaryColor),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'CampusNest',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Recruiter',
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Dashboard Overview',
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Active drives, progress, and stats',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 0.85,
      children: [
        _buildStatCard(
          'Total Job\nPostings',
          dashboardData['totalJobs']?.toString() ?? '25',
          Icons.work_outline,
          Colors.blueAccent,
        ),
        _buildStatCard(
          'Applications\nReceived',
          dashboardData['totalApplications']?.toString() ?? '120',
          Icons.assignment_outlined,
          Colors.orangeAccent,
        ),
        _buildStatCard(
          'Shortlisted\nCandidates',
          dashboardData['shortlisted']?.toString() ?? '25',
          Icons.check_circle_outline,
          Colors.green,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: CustomPallete.darkColor,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: CustomPallete.grayColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyStats() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Company Statistics',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: CustomPallete.darkColor,
            ),
          ),
          const SizedBox(height: 16),
          _buildStatRow('Total Applications:', dashboardData['totalApplications']?.toString() ?? '450'),
          const SizedBox(height: 10),
          _buildStatRow('Shortlisted Today:', dashboardData['shortlistedToday']?.toString() ?? '30'),
          const SizedBox(height: 10),
          _buildStatRow('Offers Released:', dashboardData['offersReleased']?.toString() ?? '12'),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.montserrat(fontSize: 14, color: CustomPallete.grayColor)),
        Text(value, style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.bold, color: CustomPallete.darkColor)),
      ],
    );
  }

  Widget _buildShortlistedCandidates() {
    final candidates = dashboardData['shortlistedCandidates'] as List? ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shortlisted Candidates',
          style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: CustomPallete.darkColor),
        ),
        const SizedBox(height: 10),
        if (candidates.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text('No shortlisted candidates yet', style: GoogleFonts.montserrat(fontSize: 14, color: CustomPallete.grayColor)),
            ),
          ),
      ],
    );
  }

  Widget _buildRecentActivities() {
    final activities = dashboardData['recentActivities'] as List? ?? [];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history, color: Color(0xFF5A8B8E)),
              const SizedBox(width: 8),
              Text(
                'Recent Activities',
                style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: CustomPallete.darkColor),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (activities.isEmpty)
            Center(
              child: Text('No recent activities', style: GoogleFonts.montserrat(color: CustomPallete.grayColor)),
            ),
        ],
      ),
    );
  }

  // ---------- Floating Bottom Navigation ----------
  Widget _buildFloatingNavBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: CustomPallete.darkColor.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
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
          Icon(icon,
              color: isSelected ? CustomPallete.primaryColor : CustomPallete.grayColor, size: 24),
          const SizedBox(height: 4),
          Text(label,
              style: GoogleFonts.montserrat(
                fontSize: 10,
                color: isSelected ? CustomPallete.primaryColor : CustomPallete.grayColor,
              )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F7FA),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF5A8B8E))),
      );
    }

    final pages = [
      _buildDashboardContent(),
      const RecruiterDrivesScreen(),
      const RecruiterApplicationsScreen(),
      const RecruiterNotificationsScreen(),
      const RecruiterProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(child: IndexedStack(index: _selectedIndex, children: pages)),
      bottomNavigationBar: _buildFloatingNavBar(),
    );
  }
}

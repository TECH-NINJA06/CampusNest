import 'package:flutter/material.dart';
import 'package:frontend/tpo_screens/create_drive.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class JobsManagementScreen extends StatefulWidget {
  final String title;
  const JobsManagementScreen({super.key, this.title='Jobs Management'});

  @override
  State<JobsManagementScreen> createState() => _JobsManagementScreenState();
}

class _JobsManagementScreenState extends State<JobsManagementScreen> {
  final TextEditingController searchController = TextEditingController();
  List<dynamic> drives = [];
  bool isLoading = true;
  String selectedFilter = 'All Drives';

  @override
  void initState() {
    super.initState();
    fetchDrives();
  }

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  Future<void> fetchDrives() async {
    final token = await getToken();
    if (token.isEmpty) {
      print('No token found');
      setState(() => isLoading = false);
      return;
    }

    final url = Uri.parse('https://campusnest-backend-lkue.onrender.com/api/v1/tpo/drives');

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
        print('Fetched drives: $data');
        setState(() {
          drives = data['drives'] ?? [];
          isLoading = false;
        });
      } else {
        print('Error: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching drives: $e');
      setState(() => isLoading = false);
    }
  }

  List<dynamic> getFilteredDrives() {
    List<dynamic> filtered = drives;

    // Filter by status
    if (selectedFilter == 'Upcoming') {
      filtered = drives.where((d) => d['status'] == 'Open').toList();
    } else if (selectedFilter == 'Completed') {
      filtered = drives.where((d) => d['status'] == 'Closed').toList();
    }

    if (searchController.text.isNotEmpty) {
      filtered = filtered.where((drive) {
        final company = drive['company_name']['name']?.toString() ?? '';
        final role = drive['position']?.toString() ?? '';
        final query = searchController.text.toLowerCase();
        return company.contains(query) || role.contains(query);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final filteredDrives = getFilteredDrives();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.menu, color: Colors.grey, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Search by role, company, or keyword',
                          hintStyle: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const Icon(Icons.search, color: Colors.grey, size: 20),
                  ],
                ),
              ),
            ),

            // Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildFilterChip('All Drives', selectedFilter == 'All Drives'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Upcoming', selectedFilter == 'Upcoming'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Completed', selectedFilter == 'Completed'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Current Drives Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Current Drives',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A7679),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Drives List
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF6B9B9E),
                      ),
                    )
                  : filteredDrives.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.work_off_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                searchController.text.isEmpty
                                    ? 'No drives found'
                                    : 'No drives match your search',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: filteredDrives.length,
                          itemBuilder: (context, index) {
                            return _buildDriveCard(filteredDrives[index]);
                          },
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => CreateDrivePage()));
        },
        backgroundColor: const Color(0xFF6B9B9E),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Create Drive',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() => selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFFB8D4D6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF6B9B9E) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF4A7679) : Colors.white,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildDriveCard(Map<String, dynamic> drive) {
    final isLive = drive['status'] == 'open';
    final company = drive['company_name']['name'] ?? 'Innovate Inc.';
    final role = drive['position'] ?? 'Software Engineer';
    final studentsDate = drive['application_deadline'] ?? 'For Students: 5 Oct 2025';
    final interviewDate = drive['interviewDate'] ?? 'For Interview: 12 Oct 2025';
    final applicants = drive['applicantCount']?.toString() ?? '120';
    final shortlisted = drive['shortlisted']?.toString() ?? '25';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Company Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFB8D4D6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                company.isNotEmpty ? company[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Drive Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        company,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4A7679),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isLive
                            ? const Color(0xFFD4EDDA)
                            : const Color(0xFFE2E3E5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isLive ? 'Live' : 'Closed',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isLive
                              ? const Color(0xFF155724)
                              : const Color(0xFF383D41),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  role,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4A7679),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Deadline: ${DateFormat('d MMMM yyyy').format(
                                        DateTime.parse(studentsDate),
                                      )}",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  interviewDate,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Applicants: ',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      applicants,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4A7679),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Shortlisted: ',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      shortlisted,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4A7679),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
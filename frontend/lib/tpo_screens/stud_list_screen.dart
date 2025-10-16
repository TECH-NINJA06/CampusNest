import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StudentsListScreen extends StatefulWidget {
  final String title;
  const StudentsListScreen({super.key, this.title = "Students"});

  @override
  State<StudentsListScreen> createState() => _StudentsListScreenState();
}

class _StudentsListScreenState extends State<StudentsListScreen> {
  List<dynamic> students = [];
  Map<String, dynamic> stats = {};
  bool isLoading = true;
  String selectedFilter = 'Students';
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchStudents();
  }

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  Future<void> fetchStudents() async {
    final token = await getToken();
    if (token.isEmpty) {
      print('No token found');
      setState(() => isLoading = false);
      return;
    }

    final url = Uri.parse('https://campusnest-backend-lkue.onrender.com/api/v1/tpo/students');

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
        print('Students data: $data');
        setState(() {
          students = data['students'] ?? [];
          stats = data['statistics'] ?? {};
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching students: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        'Total Students: ${stats['totalStudents'] ?? 0}  Rate: ${stats['totalStudents'] != null && stats['totalStudents'] > 0 ? ((stats['placedStudents'] ?? 0) / stats['totalStudents'] * 100).toStringAsFixed(1) : '0'}%',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Stats Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => selectedFilter = 'All'),
                          child: _buildFilterChip(
                            'All',
                            selectedFilter == 'All',
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () =>
                              setState(() => selectedFilter = 'Placed'),
                          child: _buildFilterChip(
                            'Placed',
                            selectedFilter == 'Placed',
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () =>
                              setState(() => selectedFilter = 'Unplaced'),
                          child: _buildFilterChip(
                            'Unplaced',
                            selectedFilter == 'Unplaced',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Search Stats
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6B9B9E),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            'Search',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '350',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '70%',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.menu, color: Colors.grey, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: searchController,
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
                          const Icon(
                            Icons.search,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildFilterChip('All', false),
                        const SizedBox(width: 8),
                        _buildFilterChip('Placed', true),
                        const SizedBox(width: 8),
                        _buildFilterChip('Unplaced', false),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const SizedBox(height: 16),

                    isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _buildStudentsList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : const Color(0xFFB8D4D6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? const Color(0xFF6B9B9E) : Colors.transparent,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? const Color(0xFF4A7679) : Colors.white,
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildStudentsList() {
  List<dynamic> filteredStudents = students;

  if (selectedFilter == 'Placed') {
    filteredStudents = students
        .where((s) => (s['placementStatus'] ?? '').toString().toLowerCase() == 'placed')
        .toList();
  } else if (selectedFilter == 'Unplaced') {
    filteredStudents = students
        .where((s) => (s['placementStatus'] ?? '').toString().toLowerCase() == 'unplaced')
        .toList();
  }

  if (filteredStudents.isEmpty) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.only(top: 20),
        child: Text(
          'No students found',
          style: TextStyle(color: Colors.grey, fontSize: 14),
        ),
      ),
    );
  }

  return Column(
    children: filteredStudents.map((student) => _buildStudentCard(student)).toList(),
  );
}

Widget _buildStudentCard(Map<String, dynamic> student) {
  final isPlaced =
      (student['placementStatus'] ?? '').toString().toLowerCase() == 'placed';

  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${student['firstName'] ?? ''} ${student['lastName'] ?? ''}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${student['rollNumber'] ?? ''} | ${student['department'] ?? ''}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(height: 4),
              Text(
                'CGPA: ${student['cgpa'] ?? 'N/A'}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              if (student['skills'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Wrap(
                    spacing: 6,
                    children: (student['skills'] as List<dynamic>)
                        .map((skill) => Chip(
                              label: Text(
                                skill,
                                style: const TextStyle(fontSize: 11),
                              ),
                              backgroundColor:
                                  const Color(0xFFE6F3F4),
                            ))
                        .toList(),
                  ),
                ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isPlaced
                    ? const Color(0xFFD4EDDA)
                    : const Color(0xFFF8D7DA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                student['placementStatus'] ?? '',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isPlaced
                      ? const Color(0xFF155724)
                      : const Color(0xFF721C24),
                ),
              ),
            ),
          ],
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

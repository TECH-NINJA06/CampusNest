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

    final url = Uri.parse('http://localhost:8080/api/v1/students');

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
          students = data['students'] ?? [];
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
                    // Stats Header
                    const Text(
                      'Total Students: Rate: 70%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Stats Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard('Placed', '500', const Color(0xFF6B9B9E)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatCard('Unpaid', '350', const Color(0xFF6B9B9E)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatCard('Unplaced', '150', const Color(0xFF6B9B9E)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Search Stats
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                          const Icon(Icons.search, color: Colors.grey, size: 20),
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
    // Sample data - replace with actual API data
    final sampleStudents = [
      {
        'name': 'Alice Johnson',
        'id': '23B-CO-001',
        'dept': 'COMP Dept',
        'cgpa': '7.8',
        'status': 'Placed',
        'company': 'Innovate Inc'
      },
      {
        'name': 'Rajesh Kumar',
        'id': '20B-CO-041',
        'dept': 'COMP Dept.',
        'cgpa': '7.9',
        'status': 'Placed',
        'company': 'Innovate Inc'
      },
      {
        'name': 'Priya Sharma',
        'id': '20B-CO-071',
        'dept': 'COMP Dept',
        'cgpa': '7.2',
        'status': 'Unplaced',
        'company': 'Innovate Inc'
      },
    ];

    return Column(
      children: sampleStudents.map((student) => _buildStudentCard(student)).toList(),
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student) {
    final isPlaced = student['status'] == 'Placed';
    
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
                  student['name'] ?? '',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${student['id']} | ${student['dept']}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'CGPA: ${student['cgpa']}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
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
                  student['status'] ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isPlaced 
                        ? const Color(0xFF155724) 
                        : const Color(0xFF721C24),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                student['company'] ?? '',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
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
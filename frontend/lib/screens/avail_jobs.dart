// lib/screens/job_list_page.dart

import 'package:flutter/material.dart';
import 'package:frontend/models/job_model.dart';
import 'package:frontend/screens/job_screen.dart';
import 'package:intl/intl.dart'; 

class JobListPage extends StatefulWidget {
  const JobListPage({Key? key}) : super(key: key);

  @override
  State<JobListPage> createState() => _JobListPageState();
}

class _JobListPageState extends State<JobListPage> {
  late Future<List<Job>> _jobsFuture;

  @override
  void initState() {
    super.initState();
    _jobsFuture = _fetchAllJobs();
  }

  /// Simulates fetching a list of jobs from your API.
  Future<List<Job>> _fetchAllJobs() async {
    // In a real app, this would be an http.get call to your jobs endpoint.
    // e.g., final response = await http.get(Uri.parse('https://.../api/jobs'));
    await Future.delayed(const Duration(milliseconds: 800)); // Simulate network latency

    // Mock JSON data matching your backend structure
    final mockData = [
      {
        "_id": "64d8a9e9a7b4f8e6a4b1e4a1",
        "company_name": {"_id": "64d8a9e9a7b4f8e6a4b1e4a2", "name": "Tech Corp"},
        "position": "Software Developer",
        "description": "Design, develop, and maintain high-quality software solutions. Collaborate with cross-functional teams to define, design, and ship new features.",
        "created_at": "2025-08-04T10:00:00Z",
        "application_deadline": "2025-09-15T23:59:59Z",
        "eligibility": {
          "min_cgpa": 8.0,
          "skills": ["Dart", "Flutter", "Firebase"],
          "batch": ["2025", "2026"],
          "max_backlogs": 0
        },
        "salary_range": "\$90,000 - \$120,000",
        "location": "San Francisco, CA",
        "status": "Open"
      },
      {
        "_id": "64d8a9e9a7b4f8e6a4b1e4a3",
        "company_name": {"_id": "64d8a9e9a7b4f8e6a4b1e4a4", "name": "Innovate Inc"},
        "position": "Data Analyst",
        "description": "Interpret data, analyze results using statistical techniques. Develop and implement databases, data collection systems, and data analytics strategies.",
        "created_at": "2025-08-05T11:30:00Z",
        "application_deadline": "2025-09-20T23:59:59Z",
        "eligibility": {
          "min_cgpa": 7.5,
          "skills": ["SQL", "Python", "Tableau"],
          "batch": ["2025"],
          "max_backlogs": 1
        },
        "salary_range": "\$75,000 - \$95,000",
        "location": "New York, NY",
        "status": "Open"
      }
    ];

    return mockData.map((json) => Job.fromJson(json)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Jobs'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: Colors.black87,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: FutureBuilder<List<Job>>(
        future: _jobsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No jobs found.'));
          }

          final jobs = snapshot.data!;
          return ListView.builder(
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              return JobCard(job: jobs[index]);
            },
          );
        },
      ),
    );
  }
}

// The JobCard widget used by the list page
class JobCard extends StatelessWidget {
  final Job job;

  const JobCard({Key? key, required this.job}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              job.position,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              job.company.name, // Access nested property
              style: TextStyle(fontSize: 15, color: Colors.grey[700]),
            ),
            const Divider(height: 24),
            _buildInfoRow(Icons.location_on_outlined, job.location),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.attach_money_outlined, job.salaryRange),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5D9493),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => JobDetailPage(jobId: job.id),
                    ),
                  );
                },
                child: const Text('View Details & Apply'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey[600], size: 18),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}
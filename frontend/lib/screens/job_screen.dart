// lib/screens/job_detail_page.dart

import 'package:flutter/material.dart';
import 'package:frontend/models/job_model.dart';
import 'package:intl/intl.dart';

class JobDetailPage extends StatefulWidget {
  final String jobId;

  const JobDetailPage({Key? key, required this.jobId}) : super(key: key);

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  late Future<Job> _jobFuture;

  @override
  void initState() {
    super.initState();
    _jobFuture = _fetchJobDetails(widget.jobId);
  }

  /// Simulates fetching a single job's details from your API.
  Future<Job> _fetchJobDetails(String id) async {
    // In a real app, this would be an http.get call to a specific job endpoint.
    // e.g., final response = await http.get(Uri.parse('https://.../api/jobs/$id'));
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate network latency

    // This is where you'd have a map or database lookup for all jobs.
    // We'll reuse the mock data from the list page for this example.
    final allJobs = [
      {
        "_id": "64d8a9e9a7b4f8e6a4b1e4a1",
        "company_name": {"_id": "64d8a9e9a7b4f8e6a4b1e4a2", "name": "Tech Corp"},
        "position": "Software Developer",
        "description": "Design, develop, and maintain high-quality software solutions. Collaborate with cross-functional teams to define, design, and ship new features. Ensure the performance, quality, and responsiveness of applications.",
        "created_at": "2025-08-04T10:00:00Z",
        "application_deadline": "2025-09-15T23:59:59Z",
        "eligibility": {
          "min_cgpa": 8.0,
          "skills": ["Dart", "Flutter", "Firebase", "REST APIs"],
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
        "description": "Interpret data, analyze results using statistical techniques. Develop and implement databases, data collection systems, data analytics and other strategies that optimize statistical efficiency and quality.",
        "created_at": "2025-08-05T11:30:00Z",
        "application_deadline": "2025-09-20T23:59:59Z",
        "eligibility": {
          "min_cgpa": 7.5,
          "skills": ["SQL", "Python", "Tableau", "Excel"],
          "batch": ["2025"],
          "max_backlogs": 1
        },
        "salary_range": "\$75,000 - \$95,000",
        "location": "New York, NY",
        "status": "Open"
      }
    ];

    final jobJson = allJobs.firstWhere((job) => job['_id'] == id, orElse: () => throw Exception('Job not found!'));
    return Job.fromJson(jobJson);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Details'),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: FutureBuilder<Job>(
        future: _jobFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.hasData) {
            return _buildJobDetailsView(snapshot.data!);
          }
          return const Center(child: Text('Something went wrong.'));
        },
      ),
    );
  }

  Widget _buildJobDetailsView(Job job) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(job.position, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(job.company.name, style: TextStyle(fontSize: 18, color: Colors.grey[700])),
            const SizedBox(height: 8),
            Text(job.location, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            const SizedBox(height: 24),
            _buildSectionTitle('Job Description'),
            const SizedBox(height: 8),
            Text(job.description, style: const TextStyle(fontSize: 15, height: 1.5)),
            const Divider(height: 40),
            _buildSectionTitle('Eligibility'),
            const SizedBox(height: 12),
            _buildDetailRow(Icons.grade_outlined, 'Minimum CGPA', '${job.eligibility.minCGPA}'),
            _buildDetailRow(Icons.school_outlined, 'Batches', job.eligibility.batch.join(', ')),
            _buildDetailRow(Icons.warning_amber_rounded, 'Max Backlogs', '${job.eligibility.maxBacklogs}'),
            const SizedBox(height: 12),
            Text('Required Skills', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: job.eligibility.skills.map((skill) => Chip(label: Text(skill))).toList(),
            ),
            const Divider(height: 40),
            _buildSectionTitle('Compensation & Deadline'),
            const SizedBox(height: 12),
            _buildDetailRow(Icons.attach_money, 'Salary', job.salaryRange),
            _buildDetailRow(
              Icons.calendar_today_outlined,
              'Apply By',
              DateFormat.yMMMMd().format(job.applicationDeadline), // e.g., August 15, 2025
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF21464E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                onPressed: () { /* Final application logic here */ },
                child: const Text('Apply Now'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold));
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey[700], size: 20),
          const SizedBox(width: 16),
          Expanded(child: Text('$title: ', style: const TextStyle(fontSize: 16))),
          Expanded(
            flex: 2,
            child: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
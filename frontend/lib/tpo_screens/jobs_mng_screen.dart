import 'package:flutter/material.dart';

class JobsManagementScreen extends StatelessWidget {
  final String title;
  const JobsManagementScreen({super.key, this.title = "Jobs Management"});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.work, size: 80, color: Color(0xFF5D9493)),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF21464E),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Manage all campus recruitment drives and job postings here.",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
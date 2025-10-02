import 'package:flutter/material.dart';

class StudentsListScreen extends StatelessWidget {
  final String title;
  const StudentsListScreen({super.key, this.title = "Students"});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.group, size: 80, color: Colors.blue),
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
            "View and manage student data, profiles, and placement eligibility.",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';

class ApplicationsScreen extends StatelessWidget {
  final String title;
  const ApplicationsScreen({super.key, this.title = "Applications"});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.assignment, size: 80, color: Colors.orange),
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
            "Review, filter, and process all student job applications.",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:frontend/custom_pallete.dart';
import 'package:google_fonts/google_fonts.dart';

class RecruiterDashboardScreen extends StatelessWidget {
  const RecruiterDashboardScreen({super.key});

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: CustomPallete.primaryColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Image.asset(
                  'assets/images/campusnest_logo.png',
                  width: 40,
                  height: 40,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Recruiter Dashboard',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: CustomPallete.darkColor,
                ),
              ),
            ],
          ),
          CircleAvatar(
            radius: 16,
            backgroundColor: CustomPallete.darkColor,
            child: Text(
              'RC',
              style: TextStyle(
                color: CustomPallete.lightColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CustomPallete.lightColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: CustomPallete.grayColor.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: CustomPallete.primaryColor.withOpacity(0.1),
            child: Icon(icon, color: CustomPallete.primaryColor),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                    fontSize: 14,
                    color: CustomPallete.grayColor,
                  )),
              Text(value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: CustomPallete.darkColor,
                  )),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildRecentApplications() {
    final List<Map<String, String>> applications = [
      {'name': 'John Doe', 'position': 'Flutter Developer'},
      {'name': 'Sarah Lee', 'position': 'Data Analyst'},
      {'name': 'Michael Smith', 'position': 'Backend Engineer'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Applications',
          style: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: CustomPallete.darkColor,
          ),
        ),
        const SizedBox(height: 10),
        ...applications.map((app) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: CustomPallete.primaryColor,
                child: Text(app['name']![0],
                    style: TextStyle(color: CustomPallete.lightColor)),
              ),
              title: Text(app['name']!),
              subtitle: Text(app['position']!),
              trailing: Icon(Icons.arrow_forward_ios,
                  size: 16, color: CustomPallete.grayColor),
            ),
          );
        }).toList(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomPallete.lightColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.4,
                children: [
                  _buildStatCard("Total Jobs", "24", Icons.work_outline),
                  _buildStatCard("Applicants", "320", Icons.people_outline),
                  _buildStatCard("Interviews", "15", Icons.event_note),
                  _buildStatCard("Offers", "8", Icons.check_circle_outline),
                ],
              ),
              const SizedBox(height: 30),
              _buildRecentApplications(),
            ],
          ),
        ),
      ),
    );
  }
}

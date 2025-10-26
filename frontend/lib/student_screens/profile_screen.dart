import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:frontend/chatbot.dart';
import 'package:frontend/notifications.dart';
import 'package:frontend/student_screens/resume.dart';
import 'package:frontend/screens/login_screen.dart';
import 'package:frontend/student_screens/resume_preview.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart'; // Added import
import '../custom_header.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; // Added import
import '../screens/editProf_screen.dart';
import 'package:frontend/custom_pallete.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  final Color primaryColor = CustomPallete.primaryColor;
  final Color darkColor = CustomPallete.darkColor;
  final Color secondaryColor = CustomPallete.secondaryColor;
  final Color lightColor = CustomPallete.lightColor;
  final Color grayColor = CustomPallete.grayColor;
  Map<String, dynamic>? profileData;
  bool isLoading = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightColor, // This should be lightColor as per your code
      body: Container(
        // The gradient background
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primaryColor.withOpacity(0.9), darkColor],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              CustomAppHeader(
                onProfileTap: () {},
                primaryColor: primaryColor,
                darkColor: darkColor,
                lightColor: lightColor,
                onNotificationTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationsPage(),
                  ),
                ),
              ),
              Expanded(
                child: isLoading
                    ? Center(
                        child: CircularProgressIndicator(color: lightColor),
                      )
                    : RefreshIndicator(
                        onRefresh: fetchProfile,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _profileHeader(),
                              const SizedBox(height: 24),
                              _statsCards(),
                              const SizedBox(height: 24),
                              _resumeSection(), // This is now fixed
                              const SizedBox(height: 24),
                              _skillsSection(),
                              const SizedBox(height: 24),
                              _achievementsSection(),
                              const SizedBox(height: 32),
                              _aiChatbotCard(),
                              const SizedBox(height: 20),
                              Center(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color.fromARGB(
                                      255,
                                      231,
                                      44,
                                      30,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 45,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  onPressed: () => _logout(context),
                                  child: Text(
                                    'Logout',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 65),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryColor, darkColor],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: lightColor.withOpacity(0.3),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: lightColor,
                  child: Icon(Icons.person, color: primaryColor, size: 40),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${profileData?['firstName'] ?? 'Loading...'} ${profileData?['lastName'] ?? ''}',
                      style: GoogleFonts.montserrat(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: lightColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _infoChip(
                      '${profileData?['department'] ?? 'Loading...'}',
                      Icons.school,
                    ),
                    const SizedBox(height: 4),
                    _infoChip(
                      'CGPA: ${profileData?["cgpa"] ?? "N/A"}',
                      Icons.star,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.email_outlined, color: lightColor, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${profileData?['email'] ?? 'Loading...'}',
                      style: GoogleFonts.montserrat(
                        color: lightColor.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.phone_outlined, color: lightColor, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '+91 12345 67890', // Assuming phone is not in API response
                      style: GoogleFonts.montserrat(
                        color: lightColor.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditProfilePage(),
                ),
              );
              fetchProfile();
            },
            icon: const Icon(Icons.edit, size: 18),
            label: Text('Edit Profile', style: GoogleFonts.montserrat()),
            style: ElevatedButton.styleFrom(
              backgroundColor: lightColor,
              foregroundColor: darkColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: lightColor, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.montserrat(
              color: lightColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsCards() {
    // This is still using static data as per your code.
    // To make this dynamic, you would need to fetch dashboardData['summary']
    return Row(
      children: [
        Expanded(child: _statCard('5', 'Applications', Icons.work_outline)),
        const SizedBox(width: 16),
        Expanded(child: _statCard('3', 'Interviews', Icons.calendar_today)),
        const SizedBox(width: 16),
        Expanded(child: _statCard('1', 'Offers', Icons.local_offer_outlined)),
      ],
    );
  }

  Widget _statCard(String number, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: primaryColor, size: 28),
          const SizedBox(height: 8),
          Text(
            number,
            style: GoogleFonts.montserrat(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: darkColor,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: grayColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // --- THIS IS THE FULLY UPDATED WIDGET ---
  Widget _resumeSection() {
    // It now reads the 'resumes' list from 'profileData'
    final List<dynamic> resumes = profileData?['resumes'] as List? ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [lightColor, grayColor.withOpacity(0.5)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.1),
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.description, color: primaryColor),
              ),
              const SizedBox(width: 12),
              Text(
                'My Resumes',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: darkColor,
                ),
              ),
            ],
          ),
          const Divider(height: 24),

          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (resumes.isEmpty)
            Center(
              child: Text(
                "No resumes uploaded yet.",
                style: GoogleFonts.montserrat(color: grayColor, fontSize: 14),
              ),
            )
          else
            Column(
              children: resumes
                  .map((resume) => _buildResumeTile(resume))
                  .toList(),
            ),

          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ResumeParserPage()),
                );
                if (result == true) {
                  fetchProfile();
                }
              },
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload New Resume'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: lightColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResumeTile(Map<String, dynamic> resume) {
    final fileUrl = resume['fileURL'] ?? '';
    final resumeId = resume['id'] ?? '';
    final resumeName = resume['ResumeName'] ?? resume['fileURL'];
    final uploadedAt = DateTime.tryParse(resume['uploadedAt'] ?? '');

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: grayColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.picture_as_pdf, color: Colors.red, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resumeName ?? _getFilenameFromUrl(fileUrl),
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: darkColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (uploadedAt != null)
                      Text(
                        'Uploaded ${_formatTimeAgo(uploadedAt)}',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: grayColor,
                        ),
                      ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: grayColor),
                onSelected: (value) async {
                  if (value == 'view') {
                    if (fileUrl.isNotEmpty) {
                      final uri = Uri.parse(fileUrl);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    }
                  }
                  // No 'delete' case
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: Row(
                      children: [
                        Icon(Icons.open_in_new),
                        SizedBox(width: 8),
                        Text('View'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ResumeReviewPage(
                      resumeId: resumeId,
                      resumeFileUrl: fileUrl,
                    ),
                  ),
                );
              },
              icon: Icon(
                Icons.auto_awesome_outlined,
                size: 18,
                color: primaryColor,
              ),
              label: Text(
                "Analyze with AI",
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: primaryColor.withOpacity(0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- NEW HELPER FUNCTIONS for formatting ---
  String _getFilenameFromUrl(String url) {
    try {
      return Uri.decodeComponent(url.split('/').last.split('?').first);
    } catch (e) {
      return 'resume.pdf';
    }
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return DateFormat('d MMM yyyy').format(date);
    } else if (difference.inDays > 1) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  Widget _skillsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [lightColor.withOpacity(0.3),grayColor.withOpacity(0.5),primaryColor.withOpacity(0.9), darkColor],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology, color: lightColor, size: 24),
              const SizedBox(width: 12),
              Text(
                'Skills Portfolio',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: lightColor,
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'AI Generated',
                  style: GoogleFonts.montserrat(
                    color: lightColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (isLoading)
                _skillChip('Loading...', 0.5)
              else if ((profileData?['skills'] as List<dynamic>? ?? []).isEmpty)
                _skillChip('No skills found', 0.3)
              else
                ...((profileData?['skills'] as List<dynamic>? ?? [])
                    .map<Widget>((s) {
                      if (s is String) {
                        return _skillChip(s, 0.8);
                      }
                      if (s is Map) {
                        final name = s['name']?.toString() ?? 'Skill';
                        final raw = s['proficiency'];
                        double prof = 0.8;
                        if (raw is num) {
                          prof = raw.toDouble();
                          if (prof > 1) prof = (prof / 100).clamp(0.0, 1.0);
                          prof = prof.clamp(0.0, 1.0);
                        }
                        return _skillChip(name, prof);
                      }
                      return const SizedBox.shrink();
                    })
                    .toList()),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: lightColor.withOpacity(0.8),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Skills extracted and analyzed from your resume',
                    style: GoogleFonts.montserrat(
                      color: lightColor.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _skillChip(String skill, double proficiency) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 160), // prevent overflow
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                skill,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: GoogleFonts.montserrat(
                  color: lightColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 30,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: proficiency,
                child: Container(
                  decoration: BoxDecoration(
                    color: lightColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _achievementsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.emoji_events, color: Colors.amber),
              ),
              const SizedBox(width: 12),
              Text(
                'Achievements',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: darkColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _achievementItem(
            'Dean\'s List',
            'Academic Excellence 2023',
            Icons.school,
          ),
          _achievementItem(
            'Hackathon Winner',
            'CodeFest 2023 - 1st Place',
            Icons.code,
          ),
          _achievementItem(
            'Research Publication',
            'AI in Healthcare - IEEE',
            Icons.article,
          ),
        ],
      ),
    );
  }

  Widget _achievementItem(String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: darkColor,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.montserrat(fontSize: 12, color: grayColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _aiChatbotCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            secondaryColor.withOpacity(0.3),
            primaryColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.smart_toy, color: primaryColor, size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            'AI Career Assistant',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: darkColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Get personalized career advice and interview preparation tips',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(fontSize: 14, color: primaryColor),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ChatbotPage()),
              );
            },
            icon: Icon(Icons.chat),
            label: Text('Start Chat'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: lightColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Future<String> getRole() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role') ?? '';
  }

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  Future<void> fetchProfile() async {
    final token = await getToken();
    final role = await getRole();
    if (token.isEmpty) {
      print('No token found');
      if (mounted) setState(() => isLoading = false);
      return;
    }

    final url = Uri.parse(
      'https://campusnest-backend-lkue.onrender.com/api/v1/profile/$role',
    );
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
        print('Data: $data');

        setState(() {
          // THIS IS THE FIX: Store the entire response
          profileData = data;
          isLoading = false;
        });
      } else {
        print('Failed to load profile: ${response.body}');
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching profile: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }
}

Future<void> _logout(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('auth_token');
  await prefs.remove('user_role');

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => const LoginScreen()),
    (Route<dynamic> route) => false,
  );
}

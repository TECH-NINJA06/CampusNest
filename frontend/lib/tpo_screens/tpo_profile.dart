import 'package:flutter/material.dart';
import 'package:frontend/screens/editProf_screen.dart';
import 'package:frontend/screens/login_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class TPOProfileScreen extends StatefulWidget {
  const TPOProfileScreen({super.key});

  @override
  State<TPOProfileScreen> createState() => _TPOProfileScreenState();
}

class _TPOProfileScreenState extends State<TPOProfileScreen> {
  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  static const Color primaryColor = Color(0xFF5D9493);
  static const Color secondaryColor = Color(0xFF8CA1A4);
  static const Color darkColor = Color(0xFF21464E);
  static const Color lightColor = Color(0xFFF8F9F9);
  static const Color grayColor = Color(0xFFA1B5B7);
  Map<String, dynamic>? profileData;
  bool isLoading = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [secondaryColor, grayColor, primaryColor],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _statsCards(),
                      const SizedBox(height: 24),
                      _skillsSection(),
                      const SizedBox(height: 24),
                      
                      Center(
                        child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 231, 44, 30),
                          padding: const EdgeInsets.symmetric(horizontal: 45, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        onPressed: () => _logout(context),
                        child: Text(
                          'Logout',
                          style: GoogleFonts.montserrat(
                                fontSize: 15,
                                fontWeight: FontWeight.w600, // optional: makes it semi-bold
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileHeader() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      padding: EdgeInsets.all(24),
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
            offset: Offset(0, 8),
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
                      offset: Offset(0, 4),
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
            padding: EdgeInsets.all(16),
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
                      '+91 12345 67890',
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
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => EditProfilePage()),
              );
            },
            icon: Icon(Icons.edit, size: 18),
            label: Text('Edit Profile'),
            style: ElevatedButton.styleFrom(
              backgroundColor: lightColor,
              foregroundColor: darkColor,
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

  Widget _infoChip(String text, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
    return Row(
      children: [
        Expanded(child: _statCard('5', 'Total Students', Icons.work_outline)),
        const SizedBox(width: 16),
        Expanded(child: _statCard('3', 'Actual Drives', Icons.calendar_today)),
        const SizedBox(width: 16),
        Expanded(child: _statCard('1', 'Companies Onboarded', Icons.local_offer_outlined)),
      ],
    );
  }

  Widget _statCard(String number, String label, IconData icon) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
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

  
  Widget _skillsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryColor.withOpacity(0.9), darkColor],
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

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  Future<String> getRole() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role') ?? '';
  }

  Future<void> fetchProfile() async {
    final token = await getToken();
    final role = await getRole();
    if (token.isEmpty) {
      print('No token found');
      return;
    } else {
      print('Token found: $token');
    }

    final url = Uri.parse('https://campusnest-backend-lkue.onrender.com/api/v1/profile/$role');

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
        profileData = {
          "firstName": data["firstName"] ?? "John",
          "lastName": data["lastName"] ?? "Doe",
          "email": data["email"] ?? "johndoe@example.com",
          "cgpa": data["cgpa"] ?? 8.0,
          "skills": data["skills"] ?? ["Flutter", "Go"],
          "resumeLink": data["resumeLink"] ?? "https://placeholder/resume.pdf",
        };
        isLoading = false;
      });
    } else {
      print('Failed to load profile: ${response.body}');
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




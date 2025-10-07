import 'package:flutter/material.dart';
import 'package:frontend/tpo_screens/tpo_dash.dart';
import 'package:frontend/recruiter_screens/recruiter_dash.dart';
import 'package:frontend/student_screens/stud_dash.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String selectedUserType = 'Student';
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Replace with your actual IP address
  final String backendUrl = 'http://localhost:8080/api/v1/auth/login';

  static const Color backgroundGray = Color(0xFFA1B5B7);
  static const Color lightBackground = Color(0xFFF8F9F9);
  static const Color darkTeal = Color(0xFF21464E);
  static const Color mediumTeal = Color(0xFF5D9493);
  static const Color lightTeal = Color(0xFF8CA1A4);

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> loginUser(String email, String password) async {
    try {
      final url = Uri.parse(backendUrl);
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        final role = data['user']['role'];

        // ✅ Save token locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await prefs.setString('user_role', role);

        print('Token stored: $token');

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Login Successful')));

        if (role == 'student') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => StudentDashboardScreen()),
          );
        } else if (role == 'tpo') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => TPODashboardScreen()),
          );
        } else if (role == 'rec') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => RecruiterDashboardScreen()),
          );
        }
      else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }

      } else {
        print('Login failed: ${response.body}');
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Login Failed')));
      }
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Something went wrong')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundGray,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: backgroundGray,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/campusnest_logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'C',
                          style: GoogleFonts.montserrat(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: darkTeal,
                          ),
                        ),
                        TextSpan(
                          text: 'AMPUS',
                          style: GoogleFonts.montserrat(
                            fontSize: 30,
                            fontWeight: FontWeight.w600,
                            color: darkTeal,
                          ),
                        ),
                        TextSpan(
                          text: 'N',
                          style: GoogleFonts.montserrat(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: darkTeal,
                          ),
                        ),
                        TextSpan(
                          text: 'EST',
                          style: GoogleFonts.montserrat(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: darkTeal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 60),
              Text(
                "Let's Login",
                style: GoogleFonts.montserrat(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: darkTeal,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter your information below',
                style: GoogleFonts.montserrat(fontSize: 16, color: darkTeal),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildUserTypeCard('Student', '👨‍🎓'),
                  _buildUserTypeCard('TPO', '👨‍💼'),
                  _buildUserTypeCard('Recruiter', '👨‍💻'),
                ],
              ),
              const SizedBox(height: 32),
              const Text(
                'Email address',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: darkTeal,
                ),
              ),
              const SizedBox(height: 8),
              _buildInputField(emailController, 'Enter your email'),
              const SizedBox(height: 24),
              Text(
                'Password',
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: darkTeal,
                ),
              ),
              const SizedBox(height: 8),
              _buildInputField(
                passwordController,
                'Enter your password',
                obscure: true,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mediumTeal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Login',
                    style: GoogleFonts.montserrat(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController controller,
    String hintText, {
    bool obscure = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: lightBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: lightTeal, fontSize: 16),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildUserTypeCard(String type, String emoji) {
    bool isSelected = selectedUserType == type;
    return GestureDetector(
      onTap: () => setState(() => selectedUserType = type),
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD2E3E5) : lightBackground,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? Border.all(color: mediumTeal, width: 2) : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: mediumTeal.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: GoogleFonts.montserrat(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              type,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: darkTeal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleLogin() {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
          backgroundColor: darkTeal,
        ),
      );
      return;
    }

    loginUser(emailController.text.trim(), passwordController.text.trim());
  }
}

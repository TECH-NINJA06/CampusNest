// ignore_for_file: use_super_parameters, deprecated_member_use, avoid_print

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String selectedUserType = 'Student';
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Color Palette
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundGray,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),
                
                // Logo and Title
                Row(
                  children: [
                    // Logo Image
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
                          width: 100,
                          height: 100,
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
                              color: _LoginScreenState.darkTeal,
                            ),
                          ),
                          TextSpan(
                            text: 'AMPUS',
                            style: GoogleFonts.montserrat(
                              fontSize: 30,
                              fontWeight: FontWeight.w600,
                              color: _LoginScreenState.darkTeal,
                            ),
                          ),
                          TextSpan(
                            text: 'N',
                            style: GoogleFonts.montserrat(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: _LoginScreenState.darkTeal,
                            ),
                          ),
                          TextSpan(
                            text: 'EST',
                            style: GoogleFonts.montserrat(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: _LoginScreenState.darkTeal,
                            ),
                          ),
                        ],
                      ),
                    )

                  ],
                ),
                
                const SizedBox(height: 60),
                
                // Let's Login Title
                Text(
                  "Let's Login",
                  style: GoogleFonts.montserrat(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: darkTeal,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Subtitle
                Text(
                  'Enter your information below',
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    color: Color(0xFF21464E),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // User Type Selection
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildUserTypeCard('Student', '👨‍🎓'),
                    _buildUserTypeCard('Admin', '👨‍💼'),
                    _buildUserTypeCard('Recruiter', '👨‍💻'),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Email Field
                const Text(
                  'Email address',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: darkTeal,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: lightBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Enter your email',
                      hintStyle: TextStyle(
                        color: lightTeal,
                        fontSize: 16,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Password Field
                Text(
                  'Password',
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: darkTeal,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: lightBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'Enter your password',
                      hintStyle: GoogleFonts.montserrat(
                        color: lightTeal,
                        fontSize: 16,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Login Button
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
      ),
    );
  }

  Widget _buildUserTypeCard(String type, String emoji) {
    bool isSelected = selectedUserType == type;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedUserType = type;
        });
      },
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD2E3E5) : lightBackground,
          borderRadius: BorderRadius.circular(20),
          border: isSelected 
            ? Border.all(color: mediumTeal, width: 2)
            : null,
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
            Text(
              emoji,
              style: GoogleFonts.montserrat(fontSize: 28),
            ),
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
    // Validate inputs
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
          backgroundColor: darkTeal,
        ),
      );
      return;
    }

    // Handle login logic here
    print('Login attempt:');
    print('User Type: $selectedUserType');
    print('Email: ${emailController.text}');
    print('Password: ${passwordController.text}');
    
    // Navigate to next screen or show loading indicator
    // Example: Navigator.pushReplacementNamed(context, '/home');
  }
}
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:frontend/toast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class JobDriveDetailsPage extends StatefulWidget {
  final String jobId;
  const JobDriveDetailsPage({Key? key, required this.jobId}) : super(key: key);

  @override
  State<JobDriveDetailsPage> createState() => _JobDriveDetailsPageState();
}

class _JobDriveDetailsPageState extends State<JobDriveDetailsPage> {
  // --- Theme ---
  final Color primaryColor = const Color(0xFF5D9493);
  final Color secondaryColor = const Color(0xFF8CA1A4);
  final Color darkColor = const Color(0xFF21464E);
  final Color lightColor = const Color(0xFFF8F9F9);
  final Color grayColor = const Color(0xFFA1B5B7);

  // --- State for new API structure ---
  bool _isLoading = true;
  Map<String, dynamic>? _jobDriveData;
  List<dynamic> _candidates = [];
  Map<String, dynamic>? _statistics;

  @override
  void initState() {
    super.initState();
    _fetchJobDriveDetails();
  }

  Future<String> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  Future<void> _fetchJobDriveDetails() async {
    final token = await _getToken();
    if (token.isEmpty) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    final url = Uri.parse('https://campusnest-backend-lkue.onrender.com/api/v1/recruiter/job-drives/${widget.jobId}');
    
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        print('Job Drive Details Response: ${response.body}');
        setState(() {
          _jobDriveData = data['jobDrive'];
          _candidates = data['candidates'] ?? [];
          _statistics = data['statistics'];
          _isLoading = false;
        });
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showApplicantDetails(String studentId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          builder: (_, controller) => _ApplicantDetailsSheet(
            jobId: widget.jobId,
            studentId: studentId,
            scrollController: controller,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              _buildHeader(),
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator(color: lightColor))
                    : _jobDriveData == null
                        ? Center(child: Text("Job drive not found.", style: GoogleFonts.montserrat(color: lightColor)))
                        : _buildDetailsContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: lightColor),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _jobDriveData?['position'] ?? 'Job Details',
              style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold, color: lightColor),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsContent() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _buildInfoCard(),
        const SizedBox(height: 16),
        if (_statistics != null) _buildStatisticsCard(),
        const SizedBox(height: 16),
        _buildApplicantsCard(),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: darkColor.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_jobDriveData?['company']?['Name'] ?? 'Company', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: darkColor)),
          const SizedBox(height: 12),
          _infoRow(Icons.location_on_outlined, _jobDriveData?['location'] ?? 'N/A'),
          _infoRow(Icons.attach_money_outlined, _jobDriveData?['salary_range'] ?? 'N/A'),
          _infoRow(Icons.school_outlined, 'Min CGPA: ${_jobDriveData?['eligibility']?['MinCGPA'] ?? 'N/A'}'),
          _infoRow(Icons.timer_outlined, 'Deadline: ${DateFormat('d MMM yyyy').format(DateTime.parse(_jobDriveData?['application_deadline']))}'),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: darkColor.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Drive Statistics', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: darkColor)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statTile('Total', _statistics!['totalApplications']?.toString() ?? '0', Icons.people_outline),
              _statTile('Shortlisted', _statistics!['shortlisted']?.toString() ?? '0', Icons.playlist_add_check_outlined),
              _statTile('Selected', _statistics!['selected']?.toString() ?? '0', Icons.check_circle_outline),
              _statTile('Rejected', _statistics!['rejected']?.toString() ?? '0', Icons.cancel_outlined),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildApplicantsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: darkColor.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Candidates (${_candidates.length})', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: darkColor)),
          const SizedBox(height: 16),
          if (_candidates.isEmpty)
            Center(child: Padding(padding: const EdgeInsets.all(16.0), child: Text("No applications yet.", style: GoogleFonts.montserrat(color: grayColor))))
          else
            ..._candidates.map((candidate) => _applicantTile(candidate)).toList(),
        ],
      ),
    );
  }

  Widget _applicantTile(Map<String, dynamic> candidate) {
    final student = candidate['student'];
    if (student == null) return const SizedBox.shrink();

    final status = candidate['status'] ?? 'Unknown';
    final statusColor = _getStatusColor(status);

    return GestureDetector(
      onTap: () => _showApplicantDetails(student['_id']),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12.0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: lightColor,
          border: Border.all(color: grayColor.withOpacity(0.2)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: primaryColor.withOpacity(0.1), child: Text(student['firstName']?[0] ?? '?', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${student['firstName']} ${student['lastName']}", style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, color: darkColor)),
                  const SizedBox(height: 2),
                  Text("${student['department']} • CGPA: ${student['cgpa']}", style: GoogleFonts.montserrat(color: grayColor, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Text(status, style: GoogleFonts.montserrat(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statTile(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: primaryColor, size: 24),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 20, color: darkColor)),
        Text(label, style: GoogleFonts.montserrat(color: grayColor, fontSize: 12)),
      ],
    );
  }
  
  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 18),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: GoogleFonts.montserrat(color: darkColor.withOpacity(0.8), fontSize: 14))),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'shortlisted': return Colors.orange;
      case 'rejected': return Colors.red;
      case 'selected': return Colors.purple;
      case 'applied':
      default:
        return primaryColor;
    }
  }
}

class _ApplicantDetailsSheet extends StatefulWidget {
  final String jobId;
  final String studentId;
  final ScrollController scrollController;

  const _ApplicantDetailsSheet({
    required this.jobId,
    required this.studentId,
    required this.scrollController,
  });

  @override
  State<_ApplicantDetailsSheet> createState() => _ApplicantDetailsSheetState();
}

class _ApplicantDetailsSheetState extends State<_ApplicantDetailsSheet> {
  // Theme
  final Color primaryColor = const Color(0xFF5D9493);
  final Color darkColor = const Color(0xFF21464E);
  final Color lightColor = const Color(0xFFF8F9F9);
  final Color grayColor = const Color(0xFFA1B5B7);

  // State
  bool _isLoading = true;
  Map<String, dynamic>? _details;

  @override
  void initState() {
    super.initState();
    _fetchApplicantDetails();
  }

  Future<void> _fetchApplicantDetails() async {
    final token = await SharedPreferences.getInstance().then((p) => p.getString('auth_token') ?? '');
    if (token.isEmpty) {
      if(mounted) setState(() => _isLoading = false);
      return;
    }

    final url = Uri.parse('https://campusnest-backend-lkue.onrender.com/api/v1/recruiter/job-drives/${widget.jobId}/students/${widget.studentId}');
    
    try {
      final response = await http.get(url, headers: {'Authorization': 'Bearer $token'});
      print('Applicant Details Response: ${response.body}');
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _details = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
         if(mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
       if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: grayColor.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: primaryColor))
                : _details == null
                    ? const Center(child: Text("Could not load applicant details."))
                    : _buildDetailsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsList() {
    final studentDetails = _details?['studentDetails'];
    if (studentDetails == null) return const Center(child: Text("No data found."));
    
    final student = studentDetails['student'];
    final application = studentDetails['application'];
    final otherApplications = studentDetails['otherApplications'] as List<dynamic>? ?? [];
    final List<dynamic> skills = student['skills'] ?? [];

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        Text("${student['firstName']} ${student['lastName']}", style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold, color: darkColor)),
        const SizedBox(height: 4),
        Text(student['department'] ?? 'N/A', style: GoogleFonts.montserrat(fontSize: 16, color: grayColor)),
        const SizedBox(height: 16),

        Row(
          children: [
            _infoChip("CGPA: ${student['cgpa']}", Icons.star_border),
            const SizedBox(width: 12),
            _infoChip("Status: ${application['status']}", Icons.flag_outlined),
          ],
        ),
        const Divider(height: 32),

        Text('Skills', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: darkColor)),
        const SizedBox(height: 12),
        if (skills.isEmpty)
          const Text("No skills listed.")
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills.map((skill) => Chip(
              label: Text(skill.toString(), style: GoogleFonts.montserrat(color: primaryColor, fontWeight: FontWeight.w600)),
              backgroundColor: primaryColor.withOpacity(0.1),
              side: BorderSide.none,
            )).toList(),
          ),
        const Divider(height: 32),
        
        Text('Resume', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: darkColor)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () { 
            final resumeUrl = student['resume'];
            if (resumeUrl != null && resumeUrl.isNotEmpty) {
              launchUrl(Uri.parse(resumeUrl));
            } else {
              AppToast.error(context, 'Resume not available.');
            }
           },
          icon: Icon(Icons.picture_as_pdf_outlined, color: primaryColor),
          label: Text("View Resume", style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryColor,
            side: BorderSide(color: primaryColor.withOpacity(0.5)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const Divider(height: 32),

        Text('Other Activity (${otherApplications.length})', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: darkColor)),
        const SizedBox(height: 12),
        if (otherApplications.isEmpty)
          const Text("No other applications found.")
        else
          ...otherApplications.map((app) => _buildOtherApplicationTile(app)),

        const SizedBox(height: 40),
      ],
    );
  }
  
  Widget _buildOtherApplicationTile(Map<String, dynamic> app) {
    final job = app['job'];
    final status = app['status'];
    final statusColor = _getStatusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: grayColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.work_outline, color: grayColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job['position'], style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, color: darkColor, fontSize: 14)),
                Text(job['company_name']['name'], style: GoogleFonts.montserrat(color: grayColor, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(status, style: GoogleFonts.montserrat(color: statusColor, fontWeight: FontWeight.w500, fontSize: 12)),
        ],
      ),
    );
  }
  
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'shortlisted': return Colors.orange;
      case 'rejected': return Colors.red;
      case 'selected': return Colors.purple;
      case 'applied':
      default:
        return primaryColor;
    }
  }
  
  Widget _infoChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: grayColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: grayColor, size: 16),
          const SizedBox(width: 6),
          Text(text, style: GoogleFonts.montserrat(color: darkColor, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
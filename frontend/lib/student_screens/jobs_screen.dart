import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({Key? key}) : super(key: key);

  @override
  _JobsPageState createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> with TickerProviderStateMixin {
  final Color primaryColor = const Color(0xFF5D9493);
  final Color secondaryColor = const Color(0xFF8CA1A4);
  final Color darkColor = const Color(0xFF21464E);
  final Color lightColor = const Color(0xFFF8F9F9);
  final Color grayColor = const Color(0xFFA1B5B7);

  bool isLoading = true;
  List<dynamic> jobsData = [];
  List<dynamic> filteredJobs = [];
  String selectedFilter = 'All Jobs';
  TextEditingController searchController = TextEditingController();
  late AnimationController _animationController;

  final List<String> filterOptions = [
    'All Jobs',
    'Recent',
    'High Salary',
    'Urgent',
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    fetchJobs();
  }

  @override
  void dispose() {
    _animationController.dispose();
    searchController.dispose();
    super.dispose();
  }

  void filterJobs() {
    setState(() {
      List<dynamic> temp = List.from(jobsData);

      // Apply search filter
      if (searchController.text.isNotEmpty) {
        temp = temp.where((job) {
          final position = job['Position']?.toString().toLowerCase() ?? '';
          final company = job['CompanyName']?['Name']?.toString().toLowerCase() ?? '';
          final location = job['Location']?.toString().toLowerCase() ?? '';
          final search = searchController.text.toLowerCase();
          return position.contains(search) || 
                 company.contains(search) || 
                 location.contains(search);
        }).toList();
      }

      // Apply filter
      if (selectedFilter == 'Recent') {
        temp.sort((a, b) {
          final aDate = DateTime.tryParse(a['CreatedAt'] ?? '') ?? DateTime.now();
          final bDate = DateTime.tryParse(b['CreatedAt'] ?? '') ?? DateTime.now();
          return bDate.compareTo(aDate);
        });
      } else if (selectedFilter == 'High Salary') {
        temp.sort((a, b) {
          final aSalary = _extractSalary(a['SalaryRange']?.toString() ?? '0');
          final bSalary = _extractSalary(b['SalaryRange']?.toString() ?? '0');
          return bSalary.compareTo(aSalary);
        });
      } else if (selectedFilter == 'Urgent') {
        temp = temp.where((job) {
          final deadline = DateTime.tryParse(job['ApplicationDeadline'] ?? '');
          if (deadline == null) return false;
          final daysLeft = deadline.difference(DateTime.now()).inDays;
          return daysLeft <= 7;
        }).toList();
      }

      filteredJobs = temp;
    });
  }

  double _extractSalary(String salaryRange) {
    final numbers = RegExp(r'\d+').allMatches(salaryRange);
    if (numbers.isEmpty) return 0;
    return double.tryParse(numbers.first.group(0) ?? '0') ?? 0;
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
              // Notch
              Container(
                width: 150,
                height: 30,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
              ),
              // Header
              _buildHeader(),
              // Search Bar
              _buildSearchBar(),
              // Filter Chips
              _buildFilterChips(),
              // Jobs Count
              _buildJobsCount(),
              // Jobs List
              Expanded(
                child: isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(lightColor),
                        ),
                      )
                    : filteredJobs.isEmpty
                        ? _buildEmptyState()
                        : _buildJobsList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: lightColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Icon(Icons.arrow_back, color: lightColor),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Job Opportunities',
                  style: GoogleFonts.montserrat(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: lightColor,
                  ),
                ),
                Text(
                  'Find your dream job',
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    color: lightColor.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: lightColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.filter_list,
              color: lightColor,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        onChanged: (value) => filterJobs(),
        style: GoogleFonts.montserrat(
          fontSize: 15,
          color: darkColor,
        ),
        decoration: InputDecoration(
          hintText: 'Search jobs, companies...',
          hintStyle: GoogleFonts.montserrat(
            fontSize: 15,
            color: grayColor,
          ),
          prefixIcon: Icon(Icons.search, color: primaryColor),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: grayColor),
                  onPressed: () {
                    searchController.clear();
                    filterJobs();
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: filterOptions.length,
        itemBuilder: (context, index) {
          final filter = filterOptions[index];
          final isSelected = selectedFilter == filter;
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedFilter = filter;
                filterJobs();
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? lightColor : lightColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: isSelected
                      ? lightColor
                      : lightColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Text(
                filter,
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? primaryColor : lightColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJobsCount() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Text(
            '${filteredJobs.length} ${filteredJobs.length == 1 ? 'Job' : 'Jobs'} Found',
            style: GoogleFonts.montserrat(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: lightColor,
            ),
          ),
          const Spacer(),
          if (searchController.text.isNotEmpty || selectedFilter != 'All Jobs')
            TextButton(
              onPressed: () {
                setState(() {
                  searchController.clear();
                  selectedFilter = 'All Jobs';
                  filterJobs();
                });
              },
              child: Text(
                'Clear Filters',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  color: lightColor.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildJobsList() {
    return RefreshIndicator(
      onRefresh: fetchJobs,
      color: primaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        itemCount: filteredJobs.length,
        itemBuilder: (context, index) {
          return FadeTransition(
            opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(
                  index * 0.1,
                  1.0,
                  curve: Curves.easeOut,
                ),
              ),
            ),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.3, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(
                    index * 0.1,
                    1.0,
                    curve: Curves.easeOut,
                  ),
                ),
              ),
              child: _buildJobCard(filteredJobs[index]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJobCard(Map<String, dynamic> job) {
    final deadline = DateTime.tryParse(job['ApplicationDeadline'] ?? '');
    final daysLeft = deadline?.difference(DateTime.now()).inDays ?? 0;
    final isUrgent = daysLeft <= 7 && daysLeft >= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            print('Navigating to job details for job ID: ${job['ID']}');
            // Navigator.push(
            //   context,
            //   MaterialPageRoute(
            //     builder: (context) => JobDetailsPage(
            //       jobId: job['ID'].toString(),
            //     ),
            //   ),
            // );
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryColor, darkColor],
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: Text(
                          _getCompanyInitial(
                            job['CompanyName']?['Name'] ?? 'Company',
                          ),
                          style: GoogleFonts.montserrat(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            job['Position'] ?? 'Job Title',
                            style: GoogleFonts.montserrat(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: darkColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            job['CompanyName']?['Name'] ?? 'Company Name',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              color: grayColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: Icon(
                          job['isBookmarked'] == true
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: job['isBookmarked'] == true
                              ? primaryColor
                              : grayColor,
                        ),
                        onPressed: () => _toggleBookmark(job['ID']),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              job['Location'] ?? 'Location',
                              style: GoogleFonts.montserrat(
                                fontSize: 13,
                                color: darkColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.attach_money,
                            size: 18,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            job['SalaryRange']?.toString() ?? 'Not specified',
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.work_outline,
                            size: 18,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'CGPA: ${job['Eligibility']?['MinCGPA']?.toString() ?? 'N/A'}',
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              color: darkColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isUrgent
                            ? Colors.orange.withOpacity(0.1)
                            : grayColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isUrgent ? Icons.access_time : Icons.calendar_today,
                            size: 14,
                            color: isUrgent ? Colors.orange : grayColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isUrgent
                                ? '$daysLeft days left'
                                : deadline != null
                                    ? DateFormat('d MMM').format(deadline)
                                    : 'No deadline',
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isUrgent ? Colors.orange : grayColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Posted ${_getTimeAgo(job['CreatedAt'])}',
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        color: grayColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      print('Apply to job: ${job['ID']}');
                      // Navigator.push(
                      //   context,
                      //   MaterialPageRoute(
                      //     builder: (context) => JobDetailsPage(
                      //       jobId: job['ID'].toString(),
                      //     ),
                      //   ),
                      // );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                    ),
                    child: Text(
                      'View Details',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getCompanyInitial(String companyName) {
    return companyName.isNotEmpty ? companyName[0].toUpperCase() : 'C';
  }

  String _getTimeAgo(String? dateStr) {
    if (dateStr == null) return 'recently';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return 'recently';

    final difference = DateTime.now().difference(date);
    if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} mo ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else {
      return 'just now';
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: lightColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.work_off_outlined,
              size: 64,
              color: lightColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            searchController.text.isNotEmpty
                ? 'No Jobs Found'
                : 'No Jobs Available',
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: lightColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            searchController.text.isNotEmpty
                ? 'Try different keywords'
                : 'Check back later for opportunities',
            style: GoogleFonts.montserrat(
              fontSize: 15,
              color: lightColor.withOpacity(0.7),
            ),
          ),
          if (searchController.text.isNotEmpty || selectedFilter != 'All Jobs') ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  searchController.clear();
                  selectedFilter = 'All Jobs';
                  filterJobs();
                });
              },
              icon: Icon(Icons.clear_all),
              label: Text('Clear Filters'),
              style: ElevatedButton.styleFrom(
                backgroundColor: lightColor,
                foregroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _toggleBookmark(dynamic jobId) {
    setState(() {
      for (var job in jobsData) {
        if (job['ID'] == jobId) {
          job['isBookmarked'] = !(job['isBookmarked'] ?? false);
          break;
        }
      }
      filterJobs();
    });
    _saveBookmarkStatus(jobId);
  }

  Future<void> _saveBookmarkStatus(dynamic jobId) async {
    print('Bookmark status updated for job: $jobId');
    // API call to save bookmark status
  }

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  Future<void> fetchJobs() async {
    setState(() {
      isLoading = true;
    });

    final token = await getToken();
    if (token.isEmpty) {
      print('No token found');
      setState(() {
        isLoading = false;
      });
      return;
    }

    final url = Uri.parse(
        'https://campusnest-backend-lkue.onrender.com/api/v1/student/jobs');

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
          jobsData = data;
          isLoading = false;
        });
        filterJobs();
        _animationController.forward();
      } else {
        print('Failed to load jobs: ${response.body}');
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error fetching jobs: $e');
      setState(() {
        isLoading = false;
      });
    }
  }
}
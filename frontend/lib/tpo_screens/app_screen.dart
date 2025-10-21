import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:frontend/custom_pallete.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';

class TpoAnalyticsScreen extends StatefulWidget {
  const TpoAnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<TpoAnalyticsScreen> createState() => _TpoAnalyticsScreenState();
}

class _TpoAnalyticsScreenState extends State<TpoAnalyticsScreen> with SingleTickerProviderStateMixin {
  final Color primaryColor = const Color(0xFF5D9493);
  final Color darkColor = const Color(0xFF21464E);
  final Color lightColor = const Color(0xFFF8F9F9);
  final Color grayColor = const Color(0xFFA1B5B7);

  bool _isLoading = true;
  Map<String, dynamic> _analyticsData = {};
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _fetchAnalytics();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  Future<void> _fetchAnalytics() async {
    final token = await _getToken();
    if (token.isEmpty) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    final url = Uri.parse('https://campusnest-backend-lkue.onrender.com/api/v1/tpo/analytics');
    try {
      final response = await http.get(url, headers: {'Authorization': 'Bearer $token'});
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _analyticsData = jsonDecode(response.body);
          _isLoading = false;
        });
        _animationController.forward();
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, 
      body: SafeArea(
        child: _isLoading
            ? _buildLoadingState()
            : _analyticsData.isEmpty
                ? _buildEmptyState()
                : FadeTransition(
                    opacity: _fadeAnimation,
                    child: _buildAnalyticsContent(),
                  ),
      ),
    );
  }

 Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Placement Analytics',
            style: GoogleFonts.montserrat(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: darkColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: primaryColor, strokeWidth: 3),
          const SizedBox(height: 16),
          Text("Loading analytics...", style: GoogleFonts.montserrat(color: darkColor)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: lightColor,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.analytics_outlined, size: 64, color: grayColor.withOpacity(0.5)),
          ),
          const SizedBox(height: 24),
          Text(
            "No analytics data available",
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: darkColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Analytics will appear once data is collected",
            style: GoogleFonts.montserrat(color: grayColor),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          _buildDepartmentPlacementChart(),
          const SizedBox(height: 20),
          _buildGenderAndMetrics(),
          const SizedBox(height: 20),
          _buildTopSkillsChart(),
        ],
      ),
    );
  }

  Widget _buildGenderAndMetrics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 400) { 
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildGenderChart()),
              const SizedBox(width: 20),
              Expanded(child: _buildKeyMetrics()),
            ],
          );
        } else {
          // Stack vertically on narrower screens to prevent overflow
          return Column(
            children: [
              _buildGenderChart(),
              const SizedBox(height: 20),
              _buildKeyMetrics(),
            ],
          );
        }
      },
    );
  }

  Widget _buildChartCard({required String title, required Widget chart, IconData? icon}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: darkColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: primaryColor, size: 20),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.montserrat(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(height: 200, child: chart),
        ],
      ),
    );
  }

  Widget _buildDepartmentPlacementChart() {
    final List<dynamic> departments = _analyticsData['departments'] ?? [];
    return _buildChartCard(
      title: "Placement Rate by Department",
      icon: Icons.school_rounded,
      chart: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          barGroups: departments.asMap().entries.map((entry) {
            final index = entry.key;
            final dept = entry.value;
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: (dept['placementRate'] ?? 0).toDouble(),
                  gradient: LinearGradient(
                    colors: [primaryColor, primaryColor.withOpacity(0.6)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                  width: 20,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                )
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= departments.length) return const SizedBox.shrink();
                  String name = departments[index]['department'] ?? '';
                  if (name.toLowerCase().contains('comp')) name = 'CS';
                  if (name.toLowerCase().contains('info')) name = 'IT';
                  if (name.toLowerCase().contains('elec')) name = 'ETC';
                  if (name.toLowerCase().contains('mech')) name = 'ME';
                  if (name.toLowerCase().contains('civil')) name = 'CE';
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      name,
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: darkColor,
                      ),
                    ),
                  );
                },
                reservedSize: 32,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (v, m) => Text(
                  '${v.toInt()}%',
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    color: grayColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 25,
            getDrawingHorizontalLine: (v) => FlLine(
              color: grayColor.withOpacity(0.15),
              strokeWidth: 1,
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildGenderChart() {
    final List<dynamic> genderStats = _analyticsData['genderStats'] ?? [];
    return _buildChartCard(
      title: "Gender Distribution",
      icon: Icons.people_rounded,
      chart: genderStats.isEmpty
          ? Center(
              child: Text(
                "No data",
                style: GoogleFonts.montserrat(color: grayColor),
              ),
            )
          : PieChart(
              PieChartData(
                sections: genderStats.asMap().entries.map((entry) {
                  final stat = entry.value;
                  final isMale = (stat['_id'] as String? ?? '').toLowerCase() == 'male';
                  final count = (stat['count'] ?? 0).toDouble();
                  final total = genderStats.fold<double>(0, (sum, item) => sum + (item['count'] ?? 0));
                  final percentage = total > 0 ? (count / total * 100).toStringAsFixed(1) : '0';
                  
                  return PieChartSectionData(
                    color: isMale ? primaryColor : CustomPallete.secondaryColor,
                    value: count,
                    title: '$percentage%',
                    radius: 70,
                    titleStyle: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    badgeWidget: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Text(
                        stat['_id'] ?? '',
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isMale ? primaryColor : CustomPallete.secondaryColor,
                        ),
                      ),
                    ),
                    badgePositionPercentageOffset: 1.3,
                  );
                }).toList(),
                sectionsSpace: 3,
                centerSpaceRadius: 50,
              ),
            ),
    );
  }

  Widget _buildKeyMetrics() {
    return Container(
      // REMOVED: Fixed height: 248 to prevent vertical overflow
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, darkColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.insights_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                "Key Metrics",
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20), // Added for spacing
          _metricTile(
            value: (_analyticsData['jobDrives']?[0]?['jobDrives'] ?? 0).toString(),
            label: 'Total Job Drives',
            icon: Icons.work_rounded,
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(vertical: 16), // Added for spacing
            color: Colors.white.withOpacity(0.2),
          ),
          _metricTile(
            value: (_analyticsData['placementTimeline']?['averageDaysToPlacement'] ?? 'N/A').toString(),
            label: 'Avg. Days to Placement',
            icon: Icons.timer_rounded,
          ),
        ],
      ),
    );
  }

  Widget _metricTile({required String value, required String label, required IconData icon}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.montserrat(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.montserrat(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildTopSkillsChart() {
    final List<dynamic> topSkills = _analyticsData['topSkills'] ?? [];
    return _buildChartCard(
      title: "Top In-Demand Skills",
      icon: Icons.lightbulb_rounded,
      chart: topSkills.isEmpty
          ? Center(
              child: Text(
                "No skill data",
                style: GoogleFonts.montserrat(color: grayColor),
              ),
            )
          : BarChart(
              BarChartData(
                barGroups: topSkills.take(5).toList().asMap().entries.map((entry) {
                  final index = entry.key;
                  final skill = entry.value;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: (skill['count'] ?? 0).toDouble(),
                        gradient: LinearGradient(
                          colors: [primaryColor, primaryColor.withOpacity(0.6)],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        width: 18,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  );
                }).toList(),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= 5 || index >= topSkills.length) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          space: 10,
                          child: Text(
                            topSkills[index]['_id'] ?? '',
                            style: GoogleFonts.montserrat(
                              fontSize: 11,
                              color: darkColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (v, m) => Text(
                        v.toInt().toString(),
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          color: grayColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: grayColor.withOpacity(0.15),
                    strokeWidth: 1,
                  ),
                ),
              ),
              swapAnimationDuration: const Duration(milliseconds: 600),
              swapAnimationCurve: Curves.easeInOutCubic,
            ),
    );
  }
}
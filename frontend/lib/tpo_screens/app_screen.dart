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

class _TpoAnalyticsScreenState extends State<TpoAnalyticsScreen> {
  final Color primaryColor = const Color(0xFF5D9493);
  final Color darkColor = const Color(0xFF21464E);
  final Color lightColor = const Color(0xFFF8F9F9);
  final Color grayColor = const Color(0xFFA1B5B7);

  bool _isLoading = true;
  Map<String, dynamic> _analyticsData = {};

  @override
  void initState() {
    super.initState();
    _fetchAnalytics();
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
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: primaryColor))
                : _analyticsData.isEmpty
                    ? Center(child: Text("No analytics data available.", style: GoogleFonts.montserrat(color: darkColor)))
                    : _buildAnalyticsContent(),
          ),
        ],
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
            style: GoogleFonts.montserrat(fontSize: 28, fontWeight: FontWeight.bold, color: darkColor),
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyticsContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      child: Column(
        children: [
          _buildDepartmentPlacementChart(),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildGenderChart()),
              const SizedBox(width: 20),
              Expanded(child: _buildKeyMetrics()),
            ],
          ),
          const SizedBox(height: 20),
          _buildTopSkillsChart(),
        ],
      ),
    );
  }

  Widget _buildChartCard({required String title, required Widget chart}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: darkColor.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: darkColor)),
          const SizedBox(height: 24),
          SizedBox(height: 200, child: chart),
        ],
      ),
    );
  }

  Widget _buildDepartmentPlacementChart() {
    final List<dynamic> departments = _analyticsData['departments'] ?? [];
    return _buildChartCard(
      title: "Placement Rate by Department",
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
                  color: primaryColor.withOpacity(0.8),
                  width: 16,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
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
                  // Abbreviate department names
                  String name = departments[index]['department'] ?? '';
                  if (name.toLowerCase().contains('comp')) name = 'CS';
                  if (name.toLowerCase().contains('info')) name = 'IT';
                  if (name.toLowerCase().contains('elec')) name = 'ETC';
                  return SideTitleWidget(axisSide: meta.axisSide, child: Text(name, style: GoogleFonts.montserrat(fontSize: 10)));
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (v,m) => Text('${v.toInt()}%'))),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 25, getDrawingHorizontalLine: (v) => FlLine(color: grayColor.withOpacity(0.2))),
        ),
      ),
    );
  }
  
  Widget _buildGenderChart() {
    final List<dynamic> genderStats = _analyticsData['genderStats'] ?? [];
    return _buildChartCard(
      title: "Gender Distribution",
      chart: PieChart(
        PieChartData(
          sections: genderStats.asMap().entries.map((entry) {
            final index = entry.key;
            final stat = entry.value;
            final isMale = (stat['_id'] as String? ?? '').toLowerCase() == 'male';
            return PieChartSectionData(
              color: isMale ? primaryColor : CustomPallete.secondaryColor,
              value: (stat['count'] ?? 0).toDouble(),
              title: '${stat['_id']}',
              radius: 60,
              titleStyle: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold),
            );
          }).toList(),
          sectionsSpace: 2,
          centerSpaceRadius: 40,
        ),
      ),
    );
  }

  Widget _buildKeyMetrics() {
    return Container(
      height: 244, // Same height as chart card
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: darkColor.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Key Metrics", style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: darkColor)),
          _metricTile(
            value: (_analyticsData['jobDrives']?[0]?['jobDrives'] ?? 0).toString(),
            label: 'Total Job Drives',
            icon: Icons.work_outline,
          ),
          _metricTile(
            value: (_analyticsData['placementTimeline']?['averageDaysToPlacement'] ?? 'N/A').toString(),
            label: 'Avg. Days to Placement',
            icon: Icons.timer_outlined,
          ),
        ],
      ),
    );
  }

  Widget _metricTile({required String value, required String label, required IconData icon}) {
    return Row(
      children: [
        Icon(icon, color: primaryColor, size: 24),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: darkColor)),
            Text(label, style: GoogleFonts.montserrat(color: grayColor)),
          ],
        )
      ],
    );
  }
  
Widget _buildTopSkillsChart() {
    final List<dynamic> topSkills = _analyticsData['topSkills'] ?? [];
    return _buildChartCard(
      title: "Top In-Demand Skills",
      chart: BarChart(
        BarChartData(
          barGroups: topSkills.take(5).toList().asMap().entries.map((entry) {
            final index = entry.key;
            final skill = entry.value;
            return BarChartGroupData(
              x: index,
              barRods: [BarChartRodData(toY: (skill['count'] ?? 0).toDouble(), color: primaryColor, width: 12, borderRadius: BorderRadius.circular(4))]
            );
          }).toList(),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), // We'll draw our own titles
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= 5 || index >= topSkills.length) return const SizedBox.shrink();
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    space: 8,
                    child: Text(topSkills[index]['_id'] ?? '', style: GoogleFonts.montserrat(fontSize: 10, color: grayColor)),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(show: true, drawHorizontalLine: false, verticalInterval: 1, getDrawingVerticalLine: (v) => FlLine(color: grayColor.withOpacity(0.2))),
        ),
        swapAnimationDuration: const Duration(milliseconds: 400),
        swapAnimationCurve: Curves.easeInOut,
      ), 
    );
  }
}
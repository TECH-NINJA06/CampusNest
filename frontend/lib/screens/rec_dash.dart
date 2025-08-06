import 'package:flutter/material.dart';

class RecruiterDashboardPage extends StatefulWidget {
  const RecruiterDashboardPage({Key? key}) : super(key: key);

  @override
  State<RecruiterDashboardPage> createState() => _RecruiterDashboardPageState();
}

class _RecruiterDashboardPageState extends State<RecruiterDashboardPage> {
  String selectedFilter = 'All';
  String searchQuery = '';
  bool isGridView = false;
  int selectedCandidateIndex = -1;

  final List<String> filterOptions = ['All', 'Shortlisted', 'Interview Scheduled', 'Selected', 'Rejected', 'Pending'];
  
  final List<Map<String, dynamic>> candidates = [
    {
      'name': 'Priya Sharma',
      'department': 'Computer Science',
      'gpa': 9.2,
      'skills': ['Python', 'ML', 'AWS', 'React', 'Node.js'],
      'experience': '2 Internships',
      'location': 'Mumbai, India',
      'status': 'Shortlisted',
      'appliedDate': '2024-08-01',
      'avatar': 'PS',
      'color': const Color(0xFF3B82F6),
      'projects': 3,
      'certifications': 5,
      'rating': 4.8,
      'resume': 'priya_sharma_resume.pdf',
      'email': 'priya.sharma@college.edu',
      'phone': '+91 98765 43210'
    },
    {
      'name': 'Rahul Verma',
      'department': 'Information Technology',
      'gpa': 8.8,
      'skills': ['Java', 'SQL', 'Spring Boot', 'Microservices'],
      'experience': '1 Internship',
      'location': 'Delhi, India',
      'status': 'Interview Scheduled',
      'appliedDate': '2024-07-28',
      'avatar': 'RV',
      'color': const Color(0xFF10B981),
      'projects': 4,
      'certifications': 3,
      'rating': 4.6,
      'resume': 'rahul_verma_resume.pdf',
      'email': 'rahul.verma@college.edu',
      'phone': '+91 87654 32109'
    },
    {
      'name': 'Anjali Singh',
      'department': 'Computer Science',
      'gpa': 8.5,
      'skills': ['C++', 'DSA', 'Algorithms', 'System Design'],
      'experience': 'Fresher',
      'location': 'Bangalore, India',
      'status': 'Selected',
      'appliedDate': '2024-07-25',
      'avatar': 'AS',
      'color': const Color(0xFF8B5CF6),
      'projects': 2,
      'certifications': 4,
      'rating': 4.7,
      'resume': 'anjali_singh_resume.pdf',
      'email': 'anjali.singh@college.edu',
      'phone': '+91 76543 21098'
    },
    {
      'name': 'Arjun Patel',
      'department': 'Electronics & Communication',
      'gpa': 8.9,
      'skills': ['IoT', 'Embedded Systems', 'C', 'Arduino'],
      'experience': '1 Internship',
      'location': 'Ahmedabad, India',
      'status': 'Pending',
      'appliedDate': '2024-08-02',
      'avatar': 'AP',
      'color': const Color(0xFFF59E0B),
      'projects': 5,
      'certifications': 2,
      'rating': 4.5,
      'resume': 'arjun_patel_resume.pdf',
      'email': 'arjun.patel@college.edu',
      'phone': '+91 65432 10987'
    },
    {
      'name': 'Sneha Gupta',
      'department': 'Computer Science',
      'gpa': 9.0,
      'skills': ['Flutter', 'Dart', 'Firebase', 'UI/UX'],
      'experience': '2 Internships',
      'location': 'Pune, India',
      'status': 'Shortlisted',
      'appliedDate': '2024-07-30',
      'avatar': 'SG',
      'color': const Color(0xFFEF4444),
      'projects': 6,
      'certifications': 7,
      'rating': 4.9,
      'resume': 'sneha_gupta_resume.pdf',
      'email': 'sneha.gupta@college.edu',
      'phone': '+91 54321 09876'
    },
  ];

  List<Map<String, dynamic>> get filteredCandidates {
    var filtered = candidates.where((candidate) {
      final matchesFilter = selectedFilter == 'All' || candidate['status'] == selectedFilter;
      final matchesSearch = searchQuery.isEmpty || 
          candidate['name'].toLowerCase().contains(searchQuery.toLowerCase()) ||
          candidate['department'].toLowerCase().contains(searchQuery.toLowerCase()) ||
          candidate['skills'].any((skill) => skill.toLowerCase().contains(searchQuery.toLowerCase()));
      return matchesFilter && matchesSearch;
    }).toList();
    
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopNavigation(),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: selectedCandidateIndex >= 0 ? 2 : 3,
                    child: Column(
                      children: [
                        _buildHeader(),
                        _buildFiltersAndSearch(),
                        Expanded(child: _buildCandidatesList()),
                      ],
                    ),
                  ),
                  if (selectedCandidateIndex >= 0) ...[
                    const VerticalDivider(width: 1),
                    Expanded(
                      flex: 2,
                      child: _buildCandidateDetails(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopNavigation() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.business, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TechCorp Solutions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              Text(
                'Automated Placement System',
                style: TextStyle(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildNavItem(Icons.dashboard, 'Dashboard', false),
          _buildNavItem(Icons.people, 'Candidates', true),
          _buildNavItem(Icons.notifications, 'Notifications', false),
          const SizedBox(width: 24),
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF667EEA),
                child: const Text('HR', 
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Recruiter Portal', 
                    style: TextStyle(color: Color(0xFF1E293B), fontSize: 14, fontWeight: FontWeight.w500)),
                  Text('hr@techcorp.com', 
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                ],
              ),
              const SizedBox(width: 8),
              const Icon(Icons.keyboard_arrow_down, 
                color: Color(0xFF64748B), size: 20),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF667EEA).withOpacity(0.1) : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, 
            color: isActive ? const Color(0xFF667EEA) : const Color(0xFF64748B), 
            size: 18),
          const SizedBox(width: 8),
          Text(label, 
            style: TextStyle(
              color: isActive ? const Color(0xFF667EEA) : const Color(0xFF64748B),
              fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
              fontSize: 14,
            )),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Candidate Pool',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.work, size: 16, color: Color(0xFF3B82F6)),
                        const SizedBox(width: 6),
                        const Text(
                          'Software Engineer Position',
                          style: TextStyle(
                            color: Color(0xFF3B82F6),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Showing ${filteredCandidates.length} Candidates',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _downloadAllResumes,
                icon: const Icon(Icons.download, size: 18),
                label: const Text('Download All Resumes'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () => setState(() => isGridView = !isGridView),
                icon: Icon(isGridView ? Icons.list : Icons.grid_view),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersAndSearch() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search candidates by name, department, or skills...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF667EEA), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedFilter,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF64748B)),
                  items: filterOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _getStatusColor(value),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(value),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedFilter = newValue!;
                    });
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidatesList() {
    if (filteredCandidates.isEmpty) {
      return _buildEmptyState();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: isGridView ? _buildGridView() : _buildListView(),
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      itemCount: filteredCandidates.length,
      itemBuilder: (context, index) {
        final candidate = filteredCandidates[index];
        final isSelected = selectedCandidateIndex == index;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? const Color(0xFF667EEA) : const Color(0xFFE2E8F0),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected ? [
              BoxShadow(
                color: const Color(0xFF667EEA).withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ] : [
              const BoxShadow(
                color: Color(0x05000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: InkWell(
            onTap: () => setState(() {
              selectedCandidateIndex = isSelected ? -1 : index;
            }),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: candidate['color'],
                    child: Text(
                      candidate['avatar'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              candidate['name'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildRatingStars(candidate['rating']),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.school, size: 16, color: const Color(0xFF64748B)),
                            const SizedBox(width: 6),
                            Text(
                              '${candidate['department']} • GPA: ${candidate['gpa']}',
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Icon(Icons.location_on, size: 16, color: const Color(0xFF64748B)),
                            const SizedBox(width: 6),
                            Text(
                              candidate['location'],
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: candidate['skills'].take(4).map<Widget>((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF667EEA).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                skill,
                                style: const TextStyle(
                                  color: Color(0xFF667EEA),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getStatusColor(candidate['status']).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          candidate['status'],
                          style: TextStyle(
                            color: _getStatusColor(candidate['status']),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Applied ${_formatDate(candidate['appliedDate'])}',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildActionButton(Icons.visibility, 'View', () => _viewProfile(index)),
                          const SizedBox(width: 8),
                          _buildActionButton(Icons.download, 'Resume', () => _downloadResume(candidate)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridView() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemCount: filteredCandidates.length,
      itemBuilder: (context, index) {
        final candidate = filteredCandidates[index];
        return _buildCandidateCard(candidate, index);
      },
    );
  }

  Widget _buildCandidateCard(Map<String, dynamic> candidate, int index) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: candidate['color'],
                child: Text(
                  candidate['avatar'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(candidate['status']).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  candidate['status'],
                  style: TextStyle(
                    color: _getStatusColor(candidate['status']),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            candidate['name'],
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            candidate['department'],
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.star, size: 14, color: const Color(0xFFF59E0B)),
              const SizedBox(width: 4),
              Text(
                '${candidate['gpa']}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: candidate['skills'].take(2).map<Widget>((skill) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF667EEA).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  skill,
                  style: const TextStyle(
                    color: Color(0xFF667EEA),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _viewProfile(index),
                  child: const Text('View', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _shortlistCandidate(candidate),
                  child: const Text('Shortlist', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF667EEA),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCandidateDetails() {
    if (selectedCandidateIndex < 0 || selectedCandidateIndex >= filteredCandidates.length) {
      return Container();
    }

    final candidate = filteredCandidates[selectedCandidateIndex];
    
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Candidate Profile',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => setState(() => selectedCandidateIndex = -1),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Profile Header
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: candidate['color'],
                  child: Text(
                    candidate['avatar'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        candidate['name'],
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        candidate['department'],
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildRatingStars(candidate['rating']),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            // Quick Stats
            Row(
              children: [
                Expanded(child: _buildStatCard('GPA', '${candidate['gpa']}', Icons.school)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Projects', '${candidate['projects']}', Icons.work)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Certifications', '${candidate['certifications']}', Icons.verified)),
              ],
            ),
            const SizedBox(height: 32),
            
            // Contact Information
            _buildDetailSection('Contact Information', [
              _buildDetailRow(Icons.email, 'Email', candidate['email']),
              _buildDetailRow(Icons.phone, 'Phone', candidate['phone']),
              _buildDetailRow(Icons.location_on, 'Location', candidate['location']),
            ]),
            const SizedBox(height: 24),
            
            // Skills
            _buildDetailSection('Technical Skills', [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: candidate['skills'].map<Widget>((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF667EEA).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(
                        color: Color(0xFF667EEA),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ]),
            const SizedBox(height: 24),
            
            // Experience
            _buildDetailSection('Experience', [
              _buildDetailRow(Icons.work_history, 'Experience Level', candidate['experience']),
              _buildDetailRow(Icons.calendar_today, 'Applied Date', _formatDate(candidate['appliedDate'])),
            ]),
            const SizedBox(height: 32),
            
            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _downloadResume(candidate),
                    icon: const Icon(Icons.download),
                    label: const Text('Download Resume'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _shortlistCandidate(candidate),
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Shortlist Candidate'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 28, color: const Color(0xFF64748B)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 14, color: Color(0xFF64748B))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF64748B)),
          const SizedBox(width: 12),
          Text('$label: ',
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF475569))),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontSize: 14, color: Color(0xFF334155))),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingStars(double rating) {
    return Row(
      children: List.generate(5, (index) {
        return Icon(
          index < rating.round()
              ? Icons.star
              : Icons.star_border,
          color: const Color(0xFFF59E0B),
          size: 16,
        );
      }),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Shortlisted':
        return const Color(0xFF10B981);
      case 'Interview Scheduled':
        return const Color(0xFF3B82F6);
      case 'Selected':
        return const Color(0xFF8B5CF6);
      case 'Rejected':
        return const Color(0xFFEF4444);
      case 'Pending':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  String _formatDate(String dateString) {
    DateTime date = DateTime.parse(dateString);
    return '${date.day}/${date.month}/${date.year}';
  }

  void _viewProfile(int index) {
    setState(() {
      selectedCandidateIndex = index;
    });
  }

  void _shortlistCandidate(Map<String, dynamic> candidate) {
    // Update candidate status
    setState(() {
      candidate['status'] = 'Shortlisted';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${candidate['name']} has been shortlisted!'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  void _downloadResume(Map<String, dynamic> candidate) {
    // Simulate download
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Downloading ${candidate['resume']}'),
        backgroundColor: const Color(0xFF3B82F6),
      ),
    );
  }

  void _downloadAllResumes() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Downloading all resumes...'),
        backgroundColor: Color(0xFF3B82F6),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.sentiment_dissatisfied, size: 64, color: Color(0xFF94A3B8)),
          SizedBox(height: 12),
          Text('No candidates found.',
              style: TextStyle(fontSize: 16, color: Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF667EEA),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 0,
      ),
    );
  }
}
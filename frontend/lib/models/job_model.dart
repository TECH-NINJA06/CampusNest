// lib/models/job_model.dart

// A Dart class to match your Go `EmbeddedCompany` struct
class Company {
  final String id;
  final String name;

  Company({required this.id, required this.name});

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['_id'] ?? '',
      name: json['name'] ?? 'N/A',
    );
  }
}

// A Dart class to match your Go `Eligibility` struct
class Eligibility {
  final double minCGPA;
  final List<String> skills;
  final List<String> batch;
  final int maxBacklogs;

  Eligibility({
    required this.minCGPA,
    required this.skills,
    required this.batch,
    required this.maxBacklogs,
  });

  factory Eligibility.fromJson(Map<String, dynamic> json) {
    return Eligibility(
      minCGPA: (json['min_cgpa'] ?? 0.0).toDouble(),
      skills: List<String>.from(json['skills'] ?? []),
      batch: List<String>.from(json['batch'] ?? []),
      maxBacklogs: json['max_backlogs'] ?? 99,
    );
  }
}

// The main Job class, updated to match your backend model
class Job {
  final String id;
  final Company company;
  final String position;
  final String description;
  final DateTime createdAt;
  final DateTime applicationDeadline;
  final Eligibility eligibility;
  final String salaryRange;
  final String location;
  final String status;

  Job({
    required this.id,
    required this.company,
    required this.position,
    required this.description,
    required this.createdAt,
    required this.applicationDeadline,
    required this.eligibility,
    required this.salaryRange,
    required this.location,
    required this.status,
  });

  // The factory constructor now correctly parses the JSON from your Go API
  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['_id'],
      company: Company.fromJson(json['company_name']),
      position: json['position'],
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
      applicationDeadline: DateTime.parse(json['application_deadline']),
      eligibility: Eligibility.fromJson(json['eligibility']),
      salaryRange: json['salary_range'] ?? 'Not Disclosed',
      location: json['location'] ?? 'Remote',
      status: json['status'] ?? 'Open',
    );
  }
}
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CreateDrivePage extends StatefulWidget {
  const CreateDrivePage({Key? key}) : super(key: key);

  @override
  State<CreateDrivePage> createState() => _CreateDrivePageState();
}

class _CreateDrivePageState extends State<CreateDrivePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _positionController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _salaryRangeController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _minCGPAController = TextEditingController();
  final TextEditingController _graduationYearController = TextEditingController();
  final TextEditingController _maxBacklogsController = TextEditingController();

  List<String> selectedCourses = [];
  List<String> selectedSkills = [];
  List<String> selectedBatch = [];
  DateTime? applicationDeadline;

  bool isLoading = false;

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }
  
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() || applicationDeadline == null) return;

    setState(() => isLoading = true);
    final token = await getToken(); 

    final url = Uri.parse("https://campusnest-backend-lkue.onrender.com/api/v1/tpo/drives");
    final body = {
      "company_name": {
        "name": _companyNameController.text,
      },
      "position": _positionController.text,
      "description": _descriptionController.text,
      "salary_range": _salaryRangeController.text,
      "location": _locationController.text,
      "application_deadline": applicationDeadline!.toIso8601String(),
      "eligibility": {
        "min_cgpa": double.tryParse(_minCGPAController.text) ?? 0,
        "course": selectedCourses,
        "skills": selectedSkills,
        "batch": selectedBatch,
        "graduation_year": int.tryParse(_graduationYearController.text) ?? 0,
        "max_backlogs": int.tryParse(_maxBacklogsController.text) ?? 0,
      },
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Drive created successfully!")),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed: ${response.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Drive")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(_companyNameController, "Company Name"),
              _buildTextField(_positionController, "Position"),
              _buildTextField(_descriptionController, "Description", maxLines: 3),
              _buildTextField(_salaryRangeController, "Salary Range"),
              _buildTextField(_locationController, "Location"),
              const SizedBox(height: 12),
              _buildTextField(_minCGPAController, "Minimum CGPA", keyboardType: TextInputType.number),
              _buildTextField(_graduationYearController, "Graduation Year", keyboardType: TextInputType.number),
              _buildTextField(_maxBacklogsController, "Max Backlogs", keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              _buildMultiInput("Courses", selectedCourses),
              _buildMultiInput("Skills", selectedSkills),
              _buildMultiInput("Batch", selectedBatch),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    applicationDeadline == null
                        ? "Pick Application Deadline"
                        : "Deadline: ${applicationDeadline!.toLocal()}".split('.')[0],
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => applicationDeadline = picked);
                      }
                    },
                    child: const Text("Select Date"),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Create Drive"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
      ),
    );
  }

  Widget _buildMultiInput(String title, List<String> list) {
    final TextEditingController inputController = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 6,
          children: list.map((e) => Chip(label: Text(e))).toList(),
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: inputController,
                decoration: const InputDecoration(hintText: "Add item"),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.green),
              onPressed: () {
                if (inputController.text.trim().isNotEmpty) {
                  setState(() {
                    list.add(inputController.text.trim());
                    inputController.clear();
                  });
                }
              },
            ),
          ],
        ),
      ],
    );
  }
}

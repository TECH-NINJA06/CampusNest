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
  // A global key for the form to identify and validate it.
  final _formKey = GlobalKey<FormState>();

  // Controllers for all text input fields.
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _positionController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _salaryRangeController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _minCGPAController = TextEditingController();
  final TextEditingController _graduationYearController = TextEditingController();
  final TextEditingController _maxBacklogsController = TextEditingController();

  // State variables for custom inputs.
  List<String> selectedCourses = [];
  List<String> selectedSkills = [];
  List<String> selectedBatch = [];
  DateTime? applicationDeadline;

  // Loading state for the submission button.
  bool isLoading = false;

  @override
  void dispose() {
    // Dispose controllers to free up resources.
    _companyNameController.dispose();
    _positionController.dispose();
    _descriptionController.dispose();
    _salaryRangeController.dispose();
    _locationController.dispose();
    _minCGPAController.dispose();
    _graduationYearController.dispose();
    _maxBacklogsController.dispose();
    super.dispose();
  }

  /// Fetches the authentication token from shared preferences.
  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  /// Validates the form and submits the data to the backend.
  Future<void> _submitForm() async {
    // This one line now validates all fields, including the lists and the date!
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fix the errors and fill all required fields."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return; // Stop submission if validation fails.
    }

    setState(() => isLoading = true);
    final token = await getToken();

    final url = Uri.parse("https://campusnest-backend-lkue.onrender.com/api/v1/tpo/drives");
    final body = {
      "company_name": _companyNameController.text,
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

      if (mounted) { // Check if the widget is still in the tree
        if (response.statusCode == 201 || response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Drive created successfully!"), backgroundColor: Colors.green),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed: ${response.body}"), backgroundColor: Colors.redAccent),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create New Drive")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(_companyNameController, "Company Name"),
              _buildTextField(_positionController, "Position"),
              _buildTextField(_descriptionController, "Description", maxLines: 3),
              _buildTextField(_salaryRangeController, "Salary Range"),
              _buildTextField(_locationController, "Location"),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Text("Eligibility Criteria", style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              _buildTextField(_minCGPAController, "Minimum CGPA", keyboardType: TextInputType.numberWithOptions(decimal: true)),
              _buildTextField(_graduationYearController, "Graduation Year", keyboardType: TextInputType.number),
              _buildTextField(_maxBacklogsController, "Max Backlogs Allowed", keyboardType: TextInputType.number),
              const SizedBox(height: 16),
              _buildMultiSelectFormField(title: "Eligible Courses", list: selectedCourses),
              _buildMultiSelectFormField(title: "Required Skills", list: selectedSkills),
              _buildMultiSelectFormField(title: "Eligible Batches", list: selectedBatch),
              const SizedBox(height: 12),
              _buildDatePickerFormField(),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Create Drive", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a standard text form field with validation.
  Widget _buildTextField(TextEditingController controller, String label, {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        validator: (value) => value == null || value.isEmpty ? '$label is required' : null,
      ),
    );
  }

  Widget _buildMultiSelectFormField({ required String title, required List<String> list }) {
    final TextEditingController inputController = TextEditingController();

    return FormField<List<String>>(
      initialValue: list,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please add at least one item to $title';
        }
        return null;
      },
      builder: (formFieldState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: list.map((item) => Chip(
                label: Text(item),
                onDeleted: () {
                  setState(() {
                    list.remove(item);
                    formFieldState.didChange(list); // Notify the FormField of the change
                  });
                },
              )).toList(),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: inputController,
                    decoration: InputDecoration(hintText: "Add ${title.substring(0, title.length - 1)} and press +"),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.green, size: 30),
                  onPressed: () {
                    if (inputController.text.trim().isNotEmpty) {
                      setState(() {
                        list.add(inputController.text.trim());
                        inputController.clear();
                        formFieldState.didChange(list); // Notify the FormField of the change
                      });
                    }
                  },
                ),
              ],
            ),
            if (formFieldState.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                child: Text(
                  formFieldState.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                ),
              ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  /// Builds a validated form field for the application deadline date picker.
  Widget _buildDatePickerFormField() {
    return FormField<DateTime>(
      initialValue: applicationDeadline,
      validator: (value) {
        if (value == null) {
          return 'Please select an application deadline';
        }
        return null;
      },
      builder: (formFieldState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  applicationDeadline == null
                      ? "Pick Application Deadline*"
                      : "Deadline: ${applicationDeadline!.toLocal().toString().split(' ')[0]}",
                  style: const TextStyle(fontSize: 16),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2101),
                    );
                    if (picked != null) {
                      setState(() {
                        applicationDeadline = picked;
                        formFieldState.didChange(picked); // Notify FormField of the change
                      });
                    }
                  },
                  child: const Text("Select Date"),
                ),
              ],
            ),
            if (formFieldState.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                child: Text(
                  formFieldState.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }
}
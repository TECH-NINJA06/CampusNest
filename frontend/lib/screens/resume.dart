import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ResumeParserPage extends StatefulWidget {
  const ResumeParserPage({super.key});

  @override
  State<ResumeParserPage> createState() => _ResumeParserPageState();
}

class _ResumeParserPageState extends State<ResumeParserPage> {
  bool _loading = false;
  String? _result;

  Future<Map<String, dynamic>?> fetchProfile() async {
    final token = await getToken();
    if (token.isEmpty) {
      print('No token found');
      return null;
    }

    final url = Uri.parse('https://campusnest-backend-lkue.onrender.com/api/v1/profile/student');

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      print('Failed to load profile: ${response.body}');
      return null;
    }
  }

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  Future<bool> updateResumeLinks(List<String> updatedLinks) async {
    final token = await getToken();
    if (token.isEmpty) return false;

    final url = Uri.parse(
      'https://campusnest-backend-lkue.onrender.com/api/v1/profile/student/update',
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({"resumeLink": updatedLinks}),
    );

    if (response.statusCode == 200) {
      print("Resume links updated in backend ✅");
      return true;
    } else {
      print("Failed to update profile: ${response.body}");
      return false;
    }
  }

  Future<void> _pickAndUploadResume() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result == null) return;

      Uint8List? fileBytes = result.files.single.bytes;
      String fileName = result.files.single.name;

      setState(() {
        _loading = true;
        _result = null;
      });

      String cloudName = "dd6jsu194";
      String uploadPreset = "dbms_project";

      // Upload to Cloudinary
      FormData formData = FormData.fromMap({
        "file": MultipartFile.fromBytes(fileBytes!, filename: fileName),
        "upload_preset": uploadPreset,
      });

      var response = await Dio().post(
        "https://api.cloudinary.com/v1_1/$cloudName/auto/upload",
        data: formData,
      );

      if (response.statusCode == 200) {
        String fileUrl = response.data["secure_url"];

        final profile = await fetchProfile();
        if (profile == null) return;

        // Append new resume
        List<String> resumeLinks = List<String>.from(
          profile["resumeLink"] ?? [],
        );
        resumeLinks.add(fileUrl);

        // 🔑 Update Go backend
        bool updated = await updateResumeLinks(resumeLinks);

        if (updated) {
          // 🔑 Send to Flask backend also
          var flaskResponse = await http.post(
            Uri.parse("http://localhost:5000/resume"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"resume": fileUrl}),
          );

          if (flaskResponse.statusCode == 200) {
            setState(() {
              _result =
                  "Resume uploaded, backend updated, and Flask notified 🎉";
            });
          } else {
            setState(() {
              _result = "Error sending to Flask: ${flaskResponse.body}";
            });
          }
        }
      }
    } catch (e) {
      setState(() {
        _result = "Error: $e";
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Resume Parser")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _loading ? null : _pickAndUploadResume,
              child: const Text("Upload Resume"),
            ),
            const SizedBox(height: 20),
            if (_loading) const CircularProgressIndicator(),
            if (_result != null)
              Expanded(child: SingleChildScrollView(child: Text(_result!))),
          ],
        ),
      ),
    );
  }
}

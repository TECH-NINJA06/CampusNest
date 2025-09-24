import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

class ResumeParserPage extends StatefulWidget {
  const ResumeParserPage({super.key});

  @override
  State<ResumeParserPage> createState() => _ResumeParserPageState();
}

class _ResumeParserPageState extends State<ResumeParserPage> {
  bool _loading = false;
  String? _result;

  Future<void> _pickAndUploadResume() async {
    try {
      // Pick a PDF file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result == null) return;

      File file = File(result.files.single.path!);

      setState(() {
        _loading = true;
        _result = null;
      });

      // Upload to Cloudinary
      String cloudName = "<your_cloud_name>";
      String uploadPreset = "<your_unsigned_upload_preset>";

      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(file.path),
        "upload_preset": uploadPreset,
      });

      var response = await Dio().post(
        "https://api.cloudinary.com/v1_1/$cloudName/auto/upload",
        data: formData,
      );

      if (response.statusCode == 200) {
        String fileUrl = response.data["secure_url"];

        // Call Flask API with URL
        var flaskResponse = await http.post(
          Uri.parse("http://localhost:5000/resume"), 
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"resume": fileUrl}),
        );

        if (flaskResponse.statusCode == 200) {
          setState(() {
            _result = flaskResponse.body;
          });
        } else {
          setState(() {
            _result = "Error: ${flaskResponse.body}";
          });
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
            if (_result != null) Expanded(child: SingleChildScrollView(child: Text(_result!))),
          ],
        ),
      ),
    );
  }
}

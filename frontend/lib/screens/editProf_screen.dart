import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({Key? key}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  bool isLoading = true;

  Map<String, dynamic> profileData = {
    "firstName": "",
    "lastName": "",
    "email": "",
    "cgpa": 0.0,
    "skills": [],
    "achievements": [],
  };

  final skillsController = TextEditingController();
  final achievementsController = TextEditingController();

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  Future<String> getRole() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role') ?? '';
  }

  Future<void> fetchProfile() async {
    final token = await getToken();
    final role = await getRole();
    if (token.isEmpty) {
      print('No token found');
      return;
    } else {
      print('Token found: $token');
    }

    final url = Uri.parse('https://campusnest-backend-lkue.onrender.com/api/v1/profile/$role');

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
        profileData = {
          "firstName": data["firstName"] ?? "John",
          "lastName": data["lastName"] ?? "Doe",
          "email": data["email"] ?? "johndoe@example.com",
          "cgpa": data["cgpa"] ?? 8.0,
          "skills": List<String>.from(data["skills"] ?? ["Flutter", "Go"]),
          "achievements": List<String>.from(data["achievements"] ?? []),
        };
        isLoading = false;
      });
    } else {
      print('Failed to load profile: ${response.body}');
    }
  }

  Future<void> saveProfile() async {
    final token = await getToken();
    final role = await getRole();

    final body = {
      "skills": profileData["skills"],
      "achievements": profileData["achievements"],
    };

    final url = Uri.parse('https://campusnest-backend-lkue.onrender.com/api/v1/profile/$role/update');

    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update: ${response.body}")),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // Read-only fields
            Text("Name: ${profileData["firstName"]} ${profileData["lastName"]}", style: const TextStyle(fontSize: 16)),
            Text("Email: ${profileData["email"]}", style: const TextStyle(fontSize: 16)),
            Text("CGPA: ${profileData["cgpa"]}", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),

            // Editable Skills
            const Text("Skills", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              children: (profileData["skills"] as List<String>)
                  .map((skill) => Chip(
                        label: Text(skill),
                        deleteIcon: const Icon(Icons.close),
                        onDeleted: () {
                          setState(() => profileData["skills"].remove(skill));
                        },
                      ))
                  .toList(),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: skillsController,
                    decoration: const InputDecoration(labelText: "Add Skill"),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    if (skillsController.text.isNotEmpty) {
                      setState(() {
                        profileData["skills"].add(skillsController.text.trim());
                        skillsController.clear();
                      });
                    }
                  },
                )
              ],
            ),

            const SizedBox(height: 20),

            // Editable Achievements
            const Text("Achievements", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Column(
              children: (profileData["achievements"] as List<String>)
                  .map((ach) => ListTile(
                        title: Text(ach),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            setState(() => profileData["achievements"].remove(ach));
                          },
                        ),
                      ))
                  .toList(),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: achievementsController,
                    decoration: const InputDecoration(labelText: "Add Achievement"),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    if (achievementsController.text.isNotEmpty) {
                      setState(() {
                        profileData["achievements"].add(achievementsController.text.trim());
                        achievementsController.clear();
                      });
                    }
                  },
                )
              ],
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: saveProfile,
              child: const Text("Save Changes"),
            )
          ],
        ),
      ),
    );
  }
}

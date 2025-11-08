import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:teatapp/view/Athelete/LoginScreen.dart';

class SystemSettingsPage extends StatefulWidget {
  const SystemSettingsPage({super.key});

  @override
  State<SystemSettingsPage> createState() => _SystemSettingsPageState();
}

class _SystemSettingsPageState extends State<SystemSettingsPage> {
  String backupFrequency = "Daily"; // 👈 state variable for dropdown

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6200EE), Color(0xFF9C27B0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "System Settings",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // Appearance Section
                _buildSettingsSection(
                  title: "Appearance",
                  description: "Customize the look and feel",
                  icon: Icons.color_lens,
                  options: [
                    _buildSwitchOption("Light Mode", "Use light theme"),
                    _buildSwitchOption("Dark Mode", "Use dark theme"),
                  ],
                ),

                const SizedBox(height: 20),

                // Data Management Section
                _buildSettingsSection(
                  title: "Data Management",
                  description: "Manage data sync and backups",
                  icon: Icons.storage_rounded,
                  options: [
                    _buildSwitchOption(
                      "Auto Backup",
                      "Automatically backup data daily",
                    ),
                    _buildSwitchOption("Data Sync", "Sync data across devices"),
                    _buildDropdownOption(
                      "Backup Frequency",
                      backupFrequency,
                    ), // 👈 dynamic value
                    _buildButton("Backup Now"),
                  ],
                ),

                const SizedBox(height: 20),

                // Permissions & Security Section
                _buildSettingsSection(
                  title: "Permissions & Security",
                  description: "Manage access controls",
                  icon: Icons.security_rounded,
                  options: [
                    _buildSwitchOption(
                      "Two-Factor Authentication",
                      "Add extra security layer",
                    ),
                    _buildSwitchOption(
                      "Email Notifications",
                      "Get security alerts via email",
                    ),
                    _buildSwitchOption(
                      "Login Alerts",
                      "Alert on new device login",
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Admin Accounts Section
                _buildSettingsSection(
                  title: "Admin Accounts",
                  description: "Manage admin users",
                  icon: Icons.group_outlined,
                  options: [
                    _buildAdminOption("Admin User", "admin@teat.com"),
                    ElevatedButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(
                          255,
                          253,
                          86,
                          147,
                        ),
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        minimumSize: const Size(1500, 40),
                      ),
                      child: const Text("Sign Out"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Reusable UI Widgets ---
  Widget _buildSettingsSection({
    required String title,
    required String description,
    required IconData icon,
    required List<Widget> options,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepPurpleAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 13, color: Colors.black),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...options,
        ],
      ),
    );
  }

  Widget _buildSwitchOption(String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: Switch(
          value: false,
          onChanged: (val) {},
          activeColor: Colors.deepPurple,
        ),
      ),
    );
  }

  Widget _buildDropdownOption(String title, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: DropdownButton<String>(
          value: value,
          underline: const SizedBox(),
          items: const [
            DropdownMenuItem(value: "Daily", child: Text("Daily")),
            DropdownMenuItem(value: "Weekly", child: Text("Weekly")),
            DropdownMenuItem(value: "Monthly", child: Text("Monthly")),
          ],
          onChanged: (val) {
            setState(() {
              backupFrequency = val!; // 👈 update the selected value
            });
          },
        ),
      ),
    );
  }

  Widget _buildButton(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurpleAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onPressed: () {},
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildAdminOption(String title, String email) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(email),
        trailing: TextButton(onPressed: () {}, child: const Text("Edit")),
      ),
    );
  }

  Widget _buildOutlinedButton(String text) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.deepPurpleAccent, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onPressed: () {},
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.deepPurpleAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

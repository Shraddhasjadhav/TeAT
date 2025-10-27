// import 'package:teatapp/view/Athelete/LoginScreen.dart';
// import 'package:flutter/material.dart';

// class SettingPage extends StatefulWidget {
//   const SettingPage({super.key});

//   @override
//   State<SettingPage> createState() => _SettingPageState();
// }

// class _SettingPageState extends State<SettingPage> {
//   bool darkMode = false;
//   bool notificationsEnabled = true;
//   bool soundEffectsEnabled = true;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           SizedBox(height: 50),

//           /// Title and Subtitle
//           const Text(
//             "Settings",
//             style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 4),
//           const Text(
//             "Customize your app experience",
//             style: TextStyle(color: Colors.black),
//           ),
//           const SizedBox(height: 20),

//           /// Preferences Section
//           const Text(
//             "Preferences",
//             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//           ),
//           const SizedBox(height: 10),
//           _buildCard([
//             _buildSwitchTile(
//               icon: Icons.dark_mode,
//               title: "Dark Mode",
//               subtitle: "Switch between light and dark themes",
//               value: darkMode,
//               onChanged: (val) => setState(() => darkMode = val),
//             ),
//             _buildNavigationTile(
//               icon: Icons.language,
//               title: "Language",
//               subtitle: "English",
//               onTap: () {},
//             ),
//             _buildSwitchTile(
//               icon: Icons.notifications,
//               title: "Notifications",
//               subtitle: "Get alerts for completed analysis",
//               value: notificationsEnabled,
//               onChanged: (val) => setState(() => notificationsEnabled = val),
//             ),
//             _buildSwitchTile(
//               icon: Icons.volume_up,
//               title: "Sound Effects",
//               subtitle: "Enable audio feedback",
//               value: soundEffectsEnabled,
//               onChanged: (val) => setState(() => soundEffectsEnabled = val),
//             ),
//           ]),

//           const SizedBox(height: 20),

//           /// Privacy & Security Section
//           const Text(
//             "Privacy & Security",
//             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//           ),
//           const SizedBox(height: 10),
//           _buildCard([
//             _buildNavigationTile(
//               icon: Icons.privacy_tip,
//               title: "Privacy Settings",
//               subtitle: "Manage your data and privacy",
//               onTap: () {},
//             ),
//             _buildNavigationTile(
//               icon: Icons.remove_red_eye,
//               title: "Data Usage",
//               subtitle: "View how your data is used",
//               onTap: () {},
//             ),
//           ]),

//           const SizedBox(height: 20),

//           /// Support Section
//           const Text(
//             "Support",
//             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//           ),
//           const SizedBox(height: 10),
//           _buildCard([
//             _buildNavigationTile(
//               icon: Icons.help_outline,
//               title: "Help Center",
//               subtitle: "Get help and support",
//               onTap: () {},
//             ),
//             _buildNavigationTile(
//               icon: Icons.info_outline,
//               title: "About",
//               subtitle: "App version and information",
//               onTap: () {},
//             ),
//           ]),

//           const SizedBox(height: 20),

//           /// Athlete Performance Section
//           _buildCard([
//             Column(
//               children: [
//                 const Icon(
//                   Icons.phone_android,
//                   color: Colors.deepPurple,
//                   size: 40,
//                 ),
//                 const SizedBox(height: 10),
//                 const Text(
//                   "Athlete Performance",
//                   style: TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 10),
//                 _buildNavigationTile(
//                   icon: Icons.info_outline,
//                   title: "About",
//                   subtitle: "App version and information",
//                   onTap: () {},
//                 ),
//                 const SizedBox(height: 10),
//                 ElevatedButton(
//                   onPressed: () {
//                     Navigator.of(context).pushAndRemoveUntil(
//                       MaterialPageRoute(
//                         builder: (context) {
//                           return LoginScreen();
//                         },
//                       ),
//                       (route) => false,
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color.fromARGB(255, 253, 86, 147),
//                     foregroundColor: Colors.black,
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     minimumSize: const Size(200, 50),
//                   ),
//                   child: const Text("Sign Out"),
//                 ),
//                 const SizedBox(height: 10),
//               ],
//             ),
//           ]),
//         ],
//       ),
//     );
//   }

//   /// Helper: Card with children
//   Widget _buildCard(List<Widget> children) {
//     return Card(
//       elevation: 1,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Column(children: children),
//     );
//   }

//   /// Helper: Switch Tile
//   Widget _buildSwitchTile({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required bool value,
//     required ValueChanged<bool> onChanged,
//   }) {
//     return ListTile(
//       leading: _buildIconBox(icon),
//       title: Text(title),
//       subtitle: Text(subtitle),
//       trailing: Switch(
//         value: value,
//         onChanged: onChanged,
//         activeColor: Colors.deepPurple,
//       ),
//     );
//   }

//   /// Helper: Navigation Tile
//   Widget _buildNavigationTile({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required VoidCallback onTap,
//   }) {
//     return ListTile(
//       leading: _buildIconBox(icon),
//       title: Text(title),
//       subtitle: Text(subtitle),
//       trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//       onTap: onTap,
//     );
//   }

//   /// Helper: Icon background
//   Widget _buildIconBox(IconData icon) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.deepPurple.shade100,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       padding: const EdgeInsets.all(10),
//       child: Icon(icon, color: Colors.deepPurple),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:teatapp/view/Athelete/LoginScreen.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  bool darkMode = false;
  bool notificationsEnabled = true;
  bool soundEffectsEnabled = true;

  @override
  Widget build(BuildContext context) {
    // Set colors based on darkMode toggle
    final bgColor = darkMode ? Colors.black : Colors.white;
    final textColor = darkMode ? Colors.white : Colors.black;
    final cardColor = darkMode ? Colors.grey[900] : Colors.white;
    final iconBgColor =
        darkMode ? Colors.deepPurple.shade700 : Colors.deepPurple.shade100;
    final iconColor = darkMode ? Colors.deepPurple.shade200 : Colors.deepPurple;

    return Scaffold(
      backgroundColor: bgColor,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(height: 50),

          /// Title and Subtitle
          Text(
            "Settings",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Customize your app experience",
            style: TextStyle(color: textColor),
          ),
          const SizedBox(height: 20),

          /// Preferences Section
          Text(
            "Preferences",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),
          _buildCard([
            _buildSwitchTile(
              icon: Icons.dark_mode,
              title: "Dark Mode",
              subtitle: "Switch between light and dark themes",
              value: darkMode,
              onChanged: (val) => setState(() => darkMode = val),
              iconBgColor: iconBgColor,
              iconColor: iconColor,
              textColor: textColor,
            ),
            _buildNavigationTile(
              icon: Icons.language,
              title: "Language",
              subtitle: "English",
              onTap: () {},
              iconBgColor: iconBgColor,
              iconColor: iconColor,
              textColor: textColor,
            ),
            _buildSwitchTile(
              icon: Icons.notifications,
              title: "Notifications",
              subtitle: "Get alerts for completed analysis",
              value: notificationsEnabled,
              onChanged: (val) => setState(() => notificationsEnabled = val),
              iconBgColor: iconBgColor,
              iconColor: iconColor,
              textColor: textColor,
            ),
            _buildSwitchTile(
              icon: Icons.volume_up,
              title: "Sound Effects",
              subtitle: "Enable audio feedback",
              value: soundEffectsEnabled,
              onChanged: (val) => setState(() => soundEffectsEnabled = val),
              iconBgColor: iconBgColor,
              iconColor: iconColor,
              textColor: textColor,
            ),
          ], cardColor),

          const SizedBox(height: 20),

          /// Privacy & Security Section
          Text(
            "Privacy & Security",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),
          _buildCard([
            _buildNavigationTile(
              icon: Icons.privacy_tip,
              title: "Privacy Settings",
              subtitle: "Manage your data and privacy",
              onTap: () {},
              iconBgColor: iconBgColor,
              iconColor: iconColor,
              textColor: textColor,
            ),
            _buildNavigationTile(
              icon: Icons.remove_red_eye,
              title: "Data Usage",
              subtitle: "View how your data is used",
              onTap: () {},
              iconBgColor: iconBgColor,
              iconColor: iconColor,
              textColor: textColor,
            ),
          ], cardColor),

          const SizedBox(height: 20),

          /// Support Section
          Text(
            "Support",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),
          _buildCard([
            _buildNavigationTile(
              icon: Icons.help_outline,
              title: "Help Center",
              subtitle: "Get help and support",
              onTap: () {},
              iconBgColor: iconBgColor,
              iconColor: iconColor,
              textColor: textColor,
            ),
            _buildNavigationTile(
              icon: Icons.info_outline,
              title: "About",
              subtitle: "App version and information",
              onTap: () {},
              iconBgColor: iconBgColor,
              iconColor: iconColor,
              textColor: textColor,
            ),
          ], cardColor),

          const SizedBox(height: 20),

          /// Athlete Performance Section
          _buildCard([
            Column(
              children: [
                Icon(
                  Icons.phone_android,
                  color:
                      darkMode ? Colors.deepPurple.shade200 : Colors.deepPurple,
                  size: 40,
                ),
                const SizedBox(height: 10),
                Text(
                  "Athlete Performance",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                _buildNavigationTile(
                  icon: Icons.info_outline,
                  title: "About",
                  subtitle: "App version and information",
                  onTap: () {},
                  iconBgColor: iconBgColor,
                  iconColor: iconColor,
                  textColor: textColor,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) {
                          return LoginScreen();
                        },
                      ),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 253, 86, 147),
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    minimumSize: const Size(200, 50),
                  ),
                  child: const Text("Sign Out"),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ], cardColor),
        ],
      ),
    );
  }

  /// Helper: Card with children and custom color
  Widget _buildCard(List<Widget> children, Color? color) {
    return Card(
      elevation: 1,
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(children: children),
    );
  }

  /// Helper: Switch Tile with color params
  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color iconBgColor,
    required Color iconColor,
    required Color textColor,
  }) {
    return ListTile(
      leading: _buildIconBox(icon, iconBgColor, iconColor),
      title: Text(title, style: TextStyle(color: textColor)),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: textColor.withOpacity(0.7)),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.deepPurple,
      ),
    );
  }

  /// Helper: Navigation Tile with color params
  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color iconBgColor,
    required Color iconColor,
    required Color textColor,
  }) {
    return ListTile(
      leading: _buildIconBox(icon, iconBgColor, iconColor),
      title: Text(title, style: TextStyle(color: textColor)),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: textColor.withOpacity(0.7)),
      ),
      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: textColor),
      onTap: onTap,
    );
  }

  /// Helper: Icon background with colors
  Widget _buildIconBox(IconData icon, Color bgColor, Color iconColor) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(10),
      child: Icon(icon, color: iconColor),
    );
  }
}

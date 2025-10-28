import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

// A simple model class for our session data
class Session {
  final String title;
  final String from;
  final String to;
  final Color color;

  Session({
    required this.title,
    required this.from,
    required this.to,
    this.color = const Color(0xFFE3F2FD), // Default color
  });

  // Factory constructor to create a Session from a Firestore document
  factory Session.fromFirestore(Map<String, dynamic> data) {
    return Session(
      title: data['title'] ?? 'No Title',
      from: data['from'] ?? 'N/A',
      to: data['to'] ?? 'N/A',
      // You could add a 'color' field in Firestore too
      color: Colors.blue.shade100,
    );
  }
}

class SessionSchedulingScreen extends StatefulWidget {
  const SessionSchedulingScreen({super.key});

  @override
  State<SessionSchedulingScreen> createState() =>
      _SessionSchedulingScreenState();
}

class _SessionSchedulingScreenState extends State<SessionSchedulingScreen> {
  DateTime _focusedDate = DateTime.now();
  DateTime? _selectedDate;

  bool _isLoading = true;
  // This map will hold all sessions fetched from Firestore, keyed by weekday (1-7)
  Map<int, List<Session>> _sessions = {};

  // Text controllers for the bottom sheet
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedDate = _focusedDate;
    _fetchSessions(); // Fetch sessions from Firestore when the screen loads
  }

  @override
  void dispose() {
    // Dispose controllers to free up resources
    _titleController.dispose();
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  // --- DATA FETCHING ---
  Future<void> _fetchSessions() async {
    setState(() {
      _isLoading = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
      });
      // Handle case where user is not logged in
      log("⚠️ User not logged in.");
      return;
    }

    try {
      final snapshot =
          await FirebaseFirestore.instance
              .collection("Session")
              .doc(user.uid)
              .collection("Session")
              .get();

      // Create a new map to hold the fetched sessions
      final Map<int, List<Session>> fetchedSessions = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final session = Session.fromFirestore(data);
        final day = data['day'] as int?; // Day of the week (1-7)

        if (day != null && day >= 1 && day <= 7) {
          // If the day key doesn't exist, create an empty list
          if (fetchedSessions[day] == null) {
            fetchedSessions[day] = [];
          }
          // Add the session to the list for that day
          fetchedSessions[day]!.add(session);
        }
      }

      setState(() {
        _sessions = fetchedSessions;
        _isLoading = false;
      });
    } catch (e) {
      log("🔥 Error fetching sessions: $e");
      setState(() {
        _isLoading = false;
      });
      // Optionally show a snackbar or error message to the user
    }
  }

  // --- UI BUILDING ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          _buildHeader(),
          _isLoading
              ? const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
              : _buildSessionList(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 50, right: 20, left: 20, bottom: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromRGBO(38, 1, 243, 1),
            Color.fromRGBO(23, 1, 223, 1),
            Color.fromRGBO(136, 2, 224, 1),
            Color.fromRGBO(231, 3, 220, 0.702),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildIconButton(
                Icons.arrow_back,
                onPressed: () => Navigator.of(context).pop(),
              ),
              const Text(
                'Session Scheduling',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              _buildIconButton(Icons.add, onPressed: _showAddSessionSheet),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildIconButton(
                Icons.chevron_left,
                onPressed: _goToPreviousWeek,
              ),
              Text(
                DateFormat('MMMM yyyy').format(_focusedDate),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              _buildIconButton(Icons.chevron_right, onPressed: _goToNextWeek),
            ],
          ),
          const SizedBox(height: 20),
          _buildWeekCalendar(),
        ],
      ),
    );
  }

  Widget _buildWeekCalendar() {
    List<Widget> dayWidgets = [];
    DateTime startOfWeek = _focusedDate.subtract(
      Duration(days: _focusedDate.weekday - 1),
    );

    for (int i = 0; i < 7; i++) {
      DateTime currentDate = startOfWeek.add(Duration(days: i));
      bool isSelected =
          _selectedDate != null &&
          DateUtils.isSameDay(currentDate, _selectedDate!);

      dayWidgets.add(
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _focusedDate = currentDate;
                _selectedDate = currentDate;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Text(
                    DateFormat(
                      'E',
                    ).format(currentDate), // Full day name like 'Mon'
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? Colors.deepPurple : Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('d').format(currentDate),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.deepPurple : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: dayWidgets,
    );
  }

  Widget _buildSessionList() {
    List<Session> sessionsForSelectedDay =
        _sessions[_selectedDate?.weekday ?? -1] ?? [];

    if (sessionsForSelectedDay.isEmpty) {
      return Expanded(child: _buildNoSessionsWidget());
    }

    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: sessionsForSelectedDay.length,
        itemBuilder: (context, index) {
          final session = sessionsForSelectedDay[index];
          return _buildSingleSessionItem(session);
        },
      ),
    );
  }

  Widget _buildSingleSessionItem(Session session) {
    // This widget now displays a single session item
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: session.color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            // Time column
            Column(
              children: [
                Text(
                  session.from,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),
                const Text(
                  "to",
                  style: TextStyle(color: Colors.black45, fontSize: 12),
                ),
                Text(
                  session.to,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 15),
            // Vertical divider
            Container(
              width: 2,
              height: 50,
              color: Colors.black.withOpacity(0.1),
            ),
            const SizedBox(width: 15),
            // Details column
            Expanded(
              child: Text(
                session.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSessionsWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy, size: 50, color: Colors.grey[400]),
          const SizedBox(height: 10),
          Text(
            'No sessions scheduled for this day.',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }

  // --- BOTTOM SHEET AND FORM ---
  void _showAddSessionSheet() {
    // Clear controllers before showing the sheet
    _titleController.clear();
    _fromController.clear();
    _toController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Schedule Session for ${DateFormat('MMM d').format(_selectedDate!)}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  'Title',
                  _titleController,
                  Icons.title,
                  "Workshop Title",
                ),
                _buildTimeTextField(
                  "From",
                  _fromController,
                  Icons.access_time,
                  "Start Time",
                ),
                _buildTimeTextField(
                  "To",
                  _toController,
                  Icons.access_time_filled,
                  "End Time",
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _addSession,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A11CB),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("Submit"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _addSession() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _selectedDate == null) return;

    // Basic validation
    if (_titleController.text.isEmpty ||
        _fromController.text.isEmpty ||
        _toController.text.isEmpty) {
      // Show an error snackbar
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('All fields are required.')));
      return;
    }

    final newSession = {
      "title": _titleController.text,
      "from": _fromController.text,
      "to": _toController.text,
      "day": _selectedDate!.weekday, // Store the weekday (1-7)
    };

    try {
      await FirebaseFirestore.instance
          .collection("Session")
          .doc(user.uid)
          .collection("Session")
          .add(newSession); // Use add() to auto-generate doc ID

      Navigator.pop(context); // Close the bottom sheet
      _fetchSessions(); // Refresh the list from Firestore
    } catch (e) {
      log("⚠️ Error adding session: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to add session: $e')));
    }
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon,
    String hint,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildTimeTextField(
    String label,
    TextEditingController controller,
    IconData icon,
    String hint,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        readOnly: true, // Make text field read-only
        onTap: () async {
          final time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.now(),
          );
          if (time != null) {
            // Format the time and set it to the controller
            controller.text = time.format(context);
          }
        },
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // --- HELPERS ---
  Widget _buildIconButton(IconData icon, {VoidCallback? onPressed}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  void _goToPreviousWeek() {
    setState(() {
      _focusedDate = _focusedDate.subtract(const Duration(days: 7));
      _selectedDate = _focusedDate;
    });
  }

  void _goToNextWeek() {
    setState(() {
      _focusedDate = _focusedDate.add(const Duration(days: 7));
      _selectedDate = _focusedDate;
    });
  }
}
// import 'dart:developer';

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// class SessionSchedulingScreen extends StatefulWidget {
//   const SessionSchedulingScreen({super.key});

//   @override
//   State<SessionSchedulingScreen> createState() =>
//       _SessionSchedulingScreenState();
// }

// class _SessionSchedulingScreenState extends State<SessionSchedulingScreen> {
//   DateTime _focusedDate = DateTime.now();
//   DateTime? _selectedDate;

//    String title = '';
//   String From = '';
//   String To = '';
//   String dob = '';
//   String gender = '';

//   bool isLoading = true;

//   // Text controllers
//   final TextEditingController titleController = TextEditingController();
//   final TextEditingController fromController = TextEditingController();
//   final TextEditingController toController = TextEditingController();
//   final TextEditingController dobController = TextEditingController();
//   final TextEditingController genderController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _selectedDate = _focusedDate;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       body: Column(children: [_buildHeader(), _buildSessionList()]),
//     );
//   }

//   Widget _buildHeader() {
//     return Container(
//       padding: const EdgeInsets.only(top: 50, right: 20, left: 20, bottom: 20),
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             Color.fromRGBO(38, 1, 243, 1),
//             Color.fromRGBO(23, 1, 223, 1),
//             Color.fromRGBO(136, 2, 224, 1),
//             Color.fromRGBO(231, 3, 220, 0.702),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(30),
//           bottomRight: Radius.circular(30),
//         ),
//       ),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _buildIconButton(Icons.arrow_back),
//               const Text(
//                 'Session Scheduling',
//                 style: TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               _buildIconButton(Icons.add),
//             ],
//           ),
//           const SizedBox(height: 20),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _buildIconButton(
//                 Icons.chevron_left,
//                 onPressed: _goToPreviousWeek,
//               ),
//               Text(
//                 DateFormat('MMMM yyyy').format(_focusedDate),
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.white,
//                 ),
//               ),
//               _buildIconButton(Icons.chevron_right, onPressed: _goToNextWeek),
//             ],
//           ),
//           const SizedBox(height: 20),
//           _buildWeekCalendar(),
//         ],
//       ),
//     );
//   }

//    Widget _buildTextField(String label, TextEditingController controller) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: TextField(
//         controller: controller,
//         decoration: InputDecoration(
//           labelText: label,
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//         ),
//       ),
//     );
//   }

//   void _showEditBottomSheet() {
//     titleController.text = title;
//     fromController.text = From;
//     toController.text = To;
//     dobController.text = dob;
//     genderController.text = gender;

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) {
//         return Padding(
//           padding: EdgeInsets.only(
//             left: 16,
//             right: 16,
//             top: 20,
//             bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//           ),
//           child: SingleChildScrollView(
//             child: Column(
//               children: [
//                 const Text(
//                   "Edit Profile Information",
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 16),
//                 _buildTextField('Full Name', titleController),
//                 _buildTextField('Email', fromController),
//                 _buildTextField('Phone Number', toController),
//                 _buildTextField('Date Of Birth', dobController),
//                 _buildTextField('Gender', genderController),
//                 const SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: () async {
//                     try {
//                       User? user = FirebaseAuth.instance.currentUser;
//                       if (user != null) {
//                         await FirebaseFirestore.instance
//                             .collection("Player")
//                             .doc(user.uid)
//                             .update({
//                               "Name": titleController.text,
//                               "Email": fromController.text,
//                               "Mobile": toController.text,
//                               "DateOfBirth": dobController.text,
//                               "Gender": genderController.text,
//                             });
//                       }
//                       setState(() {
//                         title = titleController.text;
//                         From = fromController.text;
//                         To = toController.text;
//                         dob = dobController.text;
//                         gender = genderController.text;
//                       });
//                       Navigator.pop(context);
//                     } catch (e) {
//                       log("⚠️ Error updating player: $e");
//                     }
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF6A11CB),
//                     foregroundColor: Colors.white,
//                     minimumSize: const Size(double.infinity, 50),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: const Text("Submit"),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildWeekCalendar() {
//     List<Widget> dayWidgets = [];
//     DateTime startOfWeek = _focusedDate.subtract(
//       Duration(days: _focusedDate.weekday % 7),
//     );

//     for (int i = 0; i < 7; i++) {
//       DateTime currentDate = startOfWeek.add(Duration(days: i));
//       bool isSelected =
//           _selectedDate != null &&
//           currentDate.day == _selectedDate!.day &&
//           currentDate.month == _selectedDate!.month &&
//           currentDate.year == _selectedDate!.year;

//       dayWidgets.add(
//         GestureDetector(
//           onTap: () {
//             setState(() {
//               _selectedDate = currentDate;
//             });
//           },
//           child: Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: isSelected ? Colors.white : Colors.transparent,
//               borderRadius: BorderRadius.circular(15),
//             ),
//             child: Column(
//               children: [
//                 Text(
//                   DateFormat('E').format(currentDate).substring(0, 3),
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: isSelected ? Colors.deepPurple : Colors.white70,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   DateFormat('d').format(currentDate),
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: isSelected ? Colors.deepPurple : Colors.white,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     }

//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: dayWidgets,
//     );
//   }

//   Widget _buildSessionList() {
//     return Expanded(
//       child: ListView.builder(
//         padding: const EdgeInsets.all(20),
//         itemCount: 7,
//         itemBuilder: (context, index) {
//           DateTime startOfWeek = _focusedDate.subtract(
//             Duration(days: _focusedDate.weekday % 7),
//           );
//           DateTime cardDate = startOfWeek.add(Duration(days: index));
//           return _buildSessionCard(DateFormat('EEEE, MMM d').format(cardDate));
//         },
//       ),
//     );
//   }

//   Widget _buildSessionCard(String title) {
//     return Card(
//       elevation: 2,
//       margin: const EdgeInsets.only(bottom: 15),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.calendar_today_outlined, color: Colors.grey[600]),
//                 const SizedBox(width: 10),
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.grey[800],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 30),
//             Center(
//               child: Column(
//                 children: [
//                   Icon(Icons.event_busy, size: 40, color: Colors.grey[400]),
//                   const SizedBox(height: 10),
//                   Text(
//                     'No sessions scheduled',
//                     style: TextStyle(color: Colors.grey[600], fontSize: 14),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildIconButton(IconData icon, {VoidCallback? onPressed}) {
//     return InkWell(
//       onTap: onPressed,
//       borderRadius: BorderRadius.circular(15),
//       child: Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.2),
//           borderRadius: BorderRadius.circular(15),
//         ),
//         child: Icon(icon, color: Colors.white),
//       ),
//     );
//   }

//   void _goToPreviousWeek() {
//     setState(() {
//       _focusedDate = _focusedDate.subtract(const Duration(days: 7));
//     });
//   }

//   void _goToNextWeek() {
//     setState(() {
//       _focusedDate = _focusedDate.add(const Duration(days: 7));
//     });
//   }
// }

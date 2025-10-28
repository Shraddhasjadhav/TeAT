import 'dart:developer';
import 'dart:io'; // NEW: Required for File operations
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart'; // NEW: Image picker package
import 'package:firebase_storage/firebase_storage.dart'; // NEW: Firebase Storage package
import 'package:teatapp/view/Athelete/BottomNavigation.dart';
import 'package:teatapp/view/Athelete/LoginScreen.dart';
import 'package:teatapp/view/Athelete/Setting_Page.dart';
import 'package:teatapp/view/Coach/coach_BottomNavigationBar.dart';

class PlayerProfile extends StatefulWidget {
  const PlayerProfile({super.key});

  @override
  State<PlayerProfile> createState() => _PlayerProfileState();
}

class _PlayerProfileState extends State<PlayerProfile>
    with SingleTickerProviderStateMixin {
  int _selectedTabIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Player data variables
  String name = '';
  String email = '';
  String phone = '';
  String dob = '';
  String gender = '';
  String profileImageUrl = ''; // NEW: To store profile image URL

  bool isLoading = true;
  bool isUploading = false; // NEW: To track image upload status

  // Text controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController genderController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();

    _loadPlayerData();
  }

  // MODIFIED: Load player data from Firestore
  Future<void> _loadPlayerData() async {
    setState(() => isLoading = true);
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot<Map<String, dynamic>> doc =
            await FirebaseFirestore.instance
                .collection("Player")
                .doc(user.uid)
                .get();

        if (doc.exists) {
          log("✅ Player data found");
          setState(() {
            name = doc.data()?["Name"] ?? "";
            email = doc.data()?["Email"] ?? "";
            phone = doc.data()?["Mobile"] ?? "";
            dob = doc.data()?["DateOfBirth"] ?? "";
            gender = doc.data()?["Gender"] ?? "";
            // NEW: Load the profile image URL
            profileImageUrl = doc.data()?["ProfileImageURL"] ?? "";
          });
        } else {
          log("⚠️ No Player document found for this user");
        }
      }
    } catch (e) {
      log("⚠️ Error loading player data: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  // NEW: Function to pick and upload image
  Future<void> _pickAndUploadImage() async {
    final ImagePicker picker = ImagePicker();
    // Pick an image from the gallery
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image == null) {
      log("No image selected");
      return;
    }

    setState(() => isUploading = true);

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        log("No user logged in");
        setState(() => isUploading = false);
        return;
      }

      // Create a reference to the Firebase Storage path
      String filePath = 'profile_pictures/${user.uid}';
      Reference storageRef = FirebaseStorage.instance
          .ref("images/")
          .child(filePath);

      // Upload the file
      File file = File(image.path);
      UploadTask uploadTask = storageRef.putFile(file);

      // Await the upload
      TaskSnapshot snapshot = await uploadTask;

      // Get the download URL
      String downloadUrl = await snapshot.ref.getDownloadURL();

      // Update Firestore with the new URL
      await FirebaseFirestore.instance
          .collection("Player")
          .doc(user.uid)
          .update({"ProfileImageURL": downloadUrl});

      // Update local state
      setState(() {
        profileImageUrl = downloadUrl;
      });

      log("✅ Profile image uploaded and URL saved.");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Profile picture updated!")));
    } catch (e) {
      log("⚠️ Error uploading image: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error uploading image: $e")));
    } finally {
      setState(() => isUploading = false);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    genderController.dispose();
    super.dispose();
  }

  // ─────────────── MAIN UI ───────────────
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: Colors.deepPurple),
        ),
      );
    }

    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildTabBar(),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: _buildProfilePictureCard(), // MODIFIED
                ),
              ),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: _buildProfileInfoCard(),
                ),
              ),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: _fadeAnimation,
                child: ElevatedButton(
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────── APP BAR ───────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leading: GestureDetector(
        onTap: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => NavigationBarExample()),
          );
        },
        child: const Icon(Icons.arrow_back, color: Colors.white),
      ),
      title: const Text(
        'Profile',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings, color: Colors.white),
          tooltip: "Settings",
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const SettingPage()),
            );
          },
        ),
      ],
      flexibleSpace: Container(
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
        ),
      ),
      elevation: 0,
      centerTitle: true,
    );
  }

  // ─────────────── TAB BAR ───────────────
  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildTabItem(0, 'Profile'),
          _buildTabItem(1, 'Notifications'),
          _buildTabItem(2, 'Preferences'),
        ],
      ),
    );
  }

  Widget _buildTabItem(int index, String title) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.deepPurple.shade50 : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color:
                  isSelected ? const Color(0xFF6A11CB) : Colors.grey.shade600,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────── PROFILE PICTURE CARD ───────────────
  // MODIFIED: This card is now tappable and displays the image
  Widget _buildProfilePictureCard() {
    return Card(
      elevation: 4,
      shadowColor: Colors.grey.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            GestureDetector(
              onTap: _pickAndUploadImage, // NEW: Triggers image picker
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: const Color(0xFFE8E0FF),

                    backgroundImage:
                        profileImageUrl.isNotEmpty
                            ? NetworkImage(profileImageUrl)
                            : null,
                    // NEW: Show loader or icon
                    child:
                        isUploading
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : (profileImageUrl.isEmpty
                                ? const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Color(0xFF6A11CB),
                                )
                                : null),
                  ),
                  // NEW: Small edit icon overlay
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          blurRadius: 3,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.edit,
                      size: 16,
                      color: Color(0xFF6A11CB),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile Picture',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tap the photo to update', // MODIFIED: Text
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────── PROFILE INFO CARD ───────────────
  Widget _buildProfileInfoCard() {
    return Card(
      elevation: 4,
      shadowColor: Colors.grey.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Profile Information',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                TextButton.icon(
                  onPressed: _showEditBottomSheet,
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF6A11CB),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow('Full Name', name),
            _buildInfoRow('Email', email),
            _buildInfoRow('Phone Number', phone),
            _buildInfoRow('Date Of Birth', dob),
            _buildInfoRow('Gender', gender, isLast: true),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(
              value.isNotEmpty ? value : "—",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────── EDIT BOTTOM SHEET ───────────────
  void _showEditBottomSheet() {
    nameController.text = name;
    emailController.text = email;
    phoneController.text = phone;
    dobController.text = dob;
    genderController.text = gender;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min, // NEW: Good practice
              children: [
                const Text(
                  "Edit Profile Information",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildTextField('Full Name', nameController),
                _buildTextField('Email', emailController),
                _buildTextField('Phone Number', phoneController),
                _buildTextField('Date Of Birth', dobController),
                _buildTextField('Gender', genderController),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      User? user = FirebaseAuth.instance.currentUser;
                      if (user != null) {
                        await FirebaseFirestore.instance
                            .collection("Player")
                            .doc(user.uid)
                            .update({
                              "Name": nameController.text,
                              "Email": emailController.text,
                              "Mobile": phoneController.text,
                              "DateOfBirth": dobController.text,
                              "Gender": genderController.text,
                            });
                      }
                      setState(() {
                        name = nameController.text;
                        email = emailController.text;
                        phone = phoneController.text;
                        dob = dobController.text;
                        gender = genderController.text;
                      });
                      Navigator.pop(context);
                    } catch (e) {
                      log("⚠️ Error updating player: $e");
                    }
                  },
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

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

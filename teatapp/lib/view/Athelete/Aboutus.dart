import 'package:flutter/material.dart';

class AboutUs extends StatelessWidget {
  const AboutUs({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About Us"),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Core2Web logo
              Image.asset("assets/Images/core2web.jpg", height: 100),
              const SizedBox(height: 20),

              // Mentor image
              Image.asset("assets/Images/Shashi sir.jpg", height: 150),
              const SizedBox(height: 20),

              const Text(
                "This project is developed as part of the Core2Web Flutter learning journey.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 15),

              const Text(
                "Project Title: TeAt",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Text(
                "Purpose: An AI-powered mobile app that makes sports talent assessment possible for anyone, anywhere.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 15),

              const Text(
                "We are thankful to Core2Web for their support and guidance throughout this journey.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 8),

              const Text(
                "Special thanks to our respected Akshay Jagtap Sir, Prajwal Sir, and Rahul Sir for teaching us valuable skills and mentoring us.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 20),

              const Text(
                "Group Leader:",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Text("Dhanashree", style: TextStyle(fontSize: 15)),
              const SizedBox(height: 15),

              const Text(
                "Group Members:",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Text("Suhas Kavade", style: TextStyle(fontSize: 15)),
              const Text("Shruti Jadhav", style: TextStyle(fontSize: 15)),
              const Text("Shraddha Jadhav", style: TextStyle(fontSize: 15)),
            ],
          ),
        ),
      ),
    );
  }
}

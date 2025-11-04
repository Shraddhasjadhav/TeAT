import 'package:flutter/material.dart';

class AboutUs extends StatelessWidget {
  const AboutUs({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("About Us"),

        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildProjectCard(textTheme),
              const SizedBox(height: 20),

              _buildAcknowledgmentsCard(textTheme, colorScheme),
              const SizedBox(height: 20),

              _buildTeamCard(textTheme, colorScheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProjectCard(TextTheme textTheme) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.transparent,
              backgroundImage: AssetImage("assets/Images/core2web.jpg"),
            ),
            const SizedBox(height: 16),
            Text(
              "Project: TeAt",
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "This project is developed as part of the Core2Web Flutter learning journey.",
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
            const Divider(height: 24, thickness: 1),
            Text("Purpose", style: textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              "An AI-powered mobile app that makes sports talent assessment possible for anyone, anywhere.",
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAcknowledgmentsCard(
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text("Acknowledgments", style: textTheme.headlineSmall),
            const SizedBox(height: 16),
            const CircleAvatar(
              radius: 60,
              backgroundImage: AssetImage("assets/Images/Shashi sir.jpg"),
            ),
            const SizedBox(height: 8),

            Text("Shashi Sir", style: textTheme.titleLarge),
            Text(
              "Mentor",
              style: textTheme.titleMedium?.copyWith(color: Colors.grey[700]),
            ),
            const Divider(height: 24, thickness: 1),
            Text(
              "We are thankful to Core2Web for their support and guidance throughout this journey.",
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              "Special thanks to our respected mentors:",
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _buildMentorTile("Akshay Jagtap Sir", colorScheme.primary),
            _buildMentorTile("Prajwal Sir", colorScheme.primary),
            _buildMentorTile("Rahul Sir", colorScheme.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamCard(TextTheme textTheme, ColorScheme colorScheme) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text("Our Team", style: textTheme.headlineSmall),
            const SizedBox(height: 16),
            // Use ListTile for a clean list
            _buildTeamMemberTile(
              "Dhanashree",
              isLeader: true,
              iconColor: Colors.amber[700]!,
            ),
            const Divider(),
            _buildTeamMemberTile(
              "Suhas Kavade",
              iconColor: colorScheme.secondary,
            ),
            _buildTeamMemberTile(
              "Shruti Jadhav",
              iconColor: colorScheme.secondary,
            ),
            _buildTeamMemberTile(
              "Shraddha Jadhav",
              iconColor: colorScheme.secondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMentorTile(String name, Color iconColor) {
    return ListTile(
      leading: Icon(Icons.school_rounded, color: iconColor),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildTeamMemberTile(
    String name, {
    bool isLeader = false,
    required Color iconColor,
  }) {
    return ListTile(
      leading: Icon(
        isLeader ? Icons.star_rounded : Icons.person_rounded,
        color: iconColor,
      ),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: isLeader ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: isLeader ? const Text("Group Leader") : null,
    );
  }
}

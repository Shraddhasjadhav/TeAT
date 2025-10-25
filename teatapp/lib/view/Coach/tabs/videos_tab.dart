import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:teatapp/view/Coach/tabs/video_card.dart';

class VideosTab extends StatelessWidget {
  const VideosTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Header
        FadeInDown(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Uploaded Videos (6)",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.download),
                label: const Text("Export All"),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Search and Filter
        FadeInDown(
          delay: const Duration(milliseconds: 200),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search videos...",
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Dropdown would go here
            ],
          ),
        ),
        const SizedBox(height: 16),

        // --- UPDATED VIDEO CARD ---
        FadeInUp(
          delay: const Duration(milliseconds: 400),
          child: const VideoCard(
            title: "Speed Training Session",
            date: "June 18, 2024",
            views: "12",
            tag: "Training",
            thumbnailUrl:
                "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTmzCGsbRgYpGw0HZP2IsifTIkfqUB4TGmMrw&s",
            videoUrl: "https://www.pexels.com/download/video/7198697/",
          ),
        ),
        const SizedBox(height: 16),

        // --- ADD A SECOND VIDEO CARD ---
        FadeInUp(
          delay: const Duration(milliseconds: 600),
          child: const VideoCard(
            title: "Agility Drills",
            date: "June 15, 2024",
            views: "45",
            tag: "Drill",
            thumbnailUrl:
                "https://images.unsplash.com/photo-1517438322305-14a07073c482?w=500",
            videoUrl:
                "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4",
          ),
        ),
      ],
    );
  }
}

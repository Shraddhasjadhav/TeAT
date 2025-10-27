import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import 'package:teatapp/view/Coach/tabs/video_card.dart';

class VideosTab extends StatelessWidget {
  VideosTab({super.key});

  final List<Map<String, dynamic>> cards = [
    {
      "videoUrl": "https://www.pexels.com/download/video/7198697/",

      "title": "Default Video",
      "date": DateFormat.yMd().format(DateTime.now()),
      "views": "12",
      "tag": "Player Video",
    },
    {
      "videoUrl": "https://www.pexels.com/download/video/7198697/",

      "title": "Speed Training Session",
      "date": "June 18, 2024",
      "views": "12",
      "tag": "Training",
    },
  ];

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
              Text(
                "Uploaded Videos (${cards.length})",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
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
            ],
          ),
        ),
        const SizedBox(height: 16),

        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final cardData = cards[index];

            return _card(
              videoUrl: cardData["videoUrl"],

              title: cardData["title"],
              date: cardData["date"],
              views: cardData["views"],
              tag: cardData["tag"],
            );
          },
        ),
      ],
    );
  }

  FadeInUp _card({
    required String videoUrl,

    required String title,
    required String date,
    required String views,
    required String tag,
  }) {
    return FadeInUp(
      delay: const Duration(milliseconds: 400),

      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: VideoCard(
          videoUrl: videoUrl,
          thumbnailUrl: "assets/Images/Logo.jpg",
          title: title,
          date: date,
          views: views,
          tag: tag,
        ),
      ),
    );
  }
}

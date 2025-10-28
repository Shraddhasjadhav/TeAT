import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class VideoCard extends StatefulWidget {
  final String videoUrl;
  final String thumbnailUrl;
  final String title;
  final Timestamp date;

  final String tag;

  const VideoCard({
    super.key,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.title,
    required this.date,

    required this.tag,
  });

  @override
  State<VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<VideoCard> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _showPlayer = false;

  @override
  void initState() {
    super.initState();
    _videoPlayerController = VideoPlayerController.networkUrl(
      Uri.parse(widget.videoUrl),
    );
  }

  void _initPlayer() async {
    _chewieController = await ChewieController(
      videoPlayerController: _videoPlayerController,

      autoPlay: true,
      looping: false,

      placeholder: Center(
        child: Image.asset(
          widget.thumbnailUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
      ),
      errorBuilder: (context, errorMessage) {
        return Center(
          child: Text(
            errorMessage,
            style: const TextStyle(color: Colors.white),
          ),
        );
      },
    );

    setState(() {
      _showPlayer = true;
    });
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: Colors.grey.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 250,
              width: 500,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.black,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child:
                    _showPlayer && _chewieController != null
                        ? SizedBox(
                          height: 250,
                          width: 500,
                          child: Chewie(controller: _chewieController!),
                        )
                        : _buildThumbnail(),
              ),
            ),
            const SizedBox(height: 12),

            // Info
            Text(
              widget.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(widget.tag),
                  backgroundColor: const Color(0xFFEAE2FD),
                ),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.download_outlined, size: 20),
                      label: const Text("Download"),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        _initPlayer;
                        CircularProgressIndicator();
                      }, // Triggers the player
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6A3DE8),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Watch"),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Thumbnail widget with play button overlay
  Widget _buildThumbnail() {
    return InkWell(
      onTap: _initPlayer, // Also triggers the player
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            widget.thumbnailUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.black54,
            child: Icon(Icons.play_arrow, color: Colors.white, size: 40),
          ),
        ],
      ),
    );
  }
}

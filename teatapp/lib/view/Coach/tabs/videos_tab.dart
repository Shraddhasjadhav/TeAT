import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import 'package:teatapp/view/Coach/tabs/video_card.dart';

class VideosTab extends StatefulWidget {
  final String email;
  VideosTab({required this.email, super.key});

  get email_id => email;
  @override
  State<VideosTab> createState() => _VideosTabState(email_id: email_id);
}

class _VideosTabState extends State<VideosTab> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getData();
  }

  final FirebaseFirestore _firebaseStorage = FirebaseFirestore.instance;
  final String email_id;
  _VideosTabState({required this.email_id});
  final Map<String, dynamic> Links = {};
  _getData() async {
    QuerySnapshot<Map<String, dynamic>> data =
        await _firebaseStorage.collection("videos").get();
    setState(() {
      log("set");
      for (var ele in data.docs) {
        log("add");
        if (ele.data()["email"] == email_id) {
          card.add(ele.data());
        }
      }
    });
  }

  List<Map<String, dynamic>> card = [];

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
                "Uploaded Videos (${card.length})",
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
          itemCount: card.length,
          itemBuilder: (context, index) {
            final cardData = card[index];

            return _card(
              videoUrl: cardData["videoUrl"],

              date: cardData["uploadedAt"],
            );
          },
        ),
      ],
    );
  }

  FadeInUp _card({required String videoUrl, required Timestamp date}) {
    return FadeInUp(
      delay: const Duration(milliseconds: 400),

      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: VideoCard(
          videoUrl: videoUrl,
          thumbnailUrl: "assets/Images/Logo.jpg",
          title: "Uploaed Video",
          date: date,

          tag: "Player Video",
        ),
      ),
    );
  }
}

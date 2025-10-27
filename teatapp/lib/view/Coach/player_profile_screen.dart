import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:teatapp/view/Coach/coach_BottomNavigationBar.dart';
import 'package:teatapp/view/Coach/player_header.dart';
import 'tabs/overview_tab.dart';
import 'tabs/stats_tab.dart';
import 'tabs/videos_tab.dart';
import 'tabs/feedback_tab.dart';

class PlayerProfileScreen extends StatefulWidget {
  final Map<String, dynamic> playerData;
  PlayerProfileScreen({required this.playerData, super.key});

  @override
  State<PlayerProfileScreen> createState() => _PlayerProfileScreenState();
}

class _PlayerProfileScreenState extends State<PlayerProfileScreen> {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> player = [];
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.playerData;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 210.0,
                floating: false,
                pinned: true,
                elevation: 0,
                backgroundColor: const Color(0xFF6A3DE8),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF6A3DE8), Color(0xFF8E44AD)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 60.0,
                      ), // Adjust for status bar
                      child: PlayerHeader(playerData: player["Name"]),
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) {
                          return CoachBottomnavigationbar();
                        },
                      ),
                    );
                  },
                ),
                actions: [
                  IconButton(
                    icon: const Icon(
                      Icons.star_border,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
              SliverPersistentHeader(
                delegate: _SliverAppBarDelegate(
                  const TabBar(
                    labelColor: Color(0xFF6A3DE8),
                    unselectedLabelColor: Colors.grey,
                    indicatorSize: TabBarIndicatorSize.label,
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                      ),
                      color: Color(0xFFF4F6FA),
                    ),
                    tabs: [
                      Tab(child: Align(child: Text("Overview"))),
                      Tab(child: Align(child: Text("Stats"))),
                      Tab(child: Align(child: Text("Videos"))),
                      Tab(child: Align(child: Text("Feedback"))),
                    ],
                  ),
                ),
                pinned: true,
              ),
            ];
          },
          body: TabBarView(
            children: [
              const OverviewTab(),
              const StatsTab(),
              VideosTab(email: player["Email"]),
              const FeedbackTab(),
            ],
          ),
        ),
      ),
    );
  }
}

// Delegate for the SliverPersistentHeader to make the TabBar stick
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Colors.white, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

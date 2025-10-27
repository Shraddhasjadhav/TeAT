import 'package:flutter/material.dart';
import 'package:teatapp/view/Coach/coach_BottomNavigationBar.dart';
import 'package:teatapp/view/Coach/player_header.dart';
import 'tabs/overview_tab.dart';
import 'tabs/stats_tab.dart';
import 'tabs/videos_tab.dart';
import 'tabs/feedback_tab.dart';

class PlayerProfileScreen extends StatelessWidget {
  const PlayerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                    child: const Padding(
                      padding: EdgeInsets.only(
                        top: 60.0,
                      ), // Adjust for status bar
                      child: PlayerHeader(),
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
              VideosTab(),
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

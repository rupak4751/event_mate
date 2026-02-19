import 'package:appwrite/models.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:event_management_app/auth.dart';
import 'package:event_management_app/constants/colors.dart';
import 'package:event_management_app/containers/custom_inpot_form.dart';
import 'package:event_management_app/containers/event_container.dart';
import 'package:event_management_app/database.dart';
import 'package:event_management_app/views/event_details.dart';
import 'package:event_management_app/views/popular_item.dart';
import 'package:event_management_app/views/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:event_management_app/views/login.dart';
import '../saved_data.dart';
import 'create_event_page.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  String userName = "";
  List<Document> events = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    userName = SavedData.getUserName();
    refresh();
  }

  void refresh() async {
    try {
      final onValue = await getAllEvents();
      setState(() {
        events = onValue;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching events: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () async {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Profile()),
              ).then((_) => refresh());
            },
            icon: Icon(Icons.account_circle_outlined),
            color: kLightGreen,
            iconSize: 30,
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Hi $userName",
                    style: TextStyle(
                      color: kLightGreen,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    "Explore events around you",
                    style: TextStyle(
                      color: kLightGreen,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!isLoading && events.isNotEmpty)
                    CarouselSlider(
                      options: CarouselOptions(
                        autoPlay: true,
                        autoPlayInterval: const Duration(seconds: 5),
                        aspectRatio: 16 / 9,
                        viewportFraction: 0.99,
                        enlargeCenterPage: true,
                        scrollDirection: Axis.horizontal,
                      ),
                      items: List.generate(
                        events.length.clamp(0, 4),
                            (index) => EventContainer(data: events[index]),
                      ),
                    )
                  else if (!isLoading)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Text(
                          "No events available",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    "Popular Events ",
                    style: TextStyle(
                      color: kLightGreen,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              Container(
                color: const Color(0xFF2E2E2E),
                child: isLoading
                    ? const SizedBox()
                    : Column(
                  children: [
                    for (int i = 0; i < events.length && i < 5; i++) ...[
                      PopularItem(
                        eventData: events[i],
                        index: i + 1,
                      ),
                      const Divider(),
                    ],
                  ],
                ),
              )
            ]),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 2, top: 8, left: 6, right: 6),
              child: Text(
                "All Events",
                style: TextStyle(
                  color: kLightGreen,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) => EventContainer(data: events[index]),
              childCount: events.length,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CreateEventPage()),
          );
          refresh();
        },
        child: Icon(Icons.add, color: Colors.black),
        backgroundColor: kLightGreen,
      ),
    );
  }
}

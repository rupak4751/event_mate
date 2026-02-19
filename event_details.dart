import 'package:appwrite/models.dart';
import 'package:event_management_app/constants/colors.dart';
import 'package:event_management_app/containers/format_datetime.dart';
import 'package:event_management_app/database.dart';
import 'package:event_management_app/saved_data.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EventDetails extends StatefulWidget {
  final Document data;
  const EventDetails({super.key, required this.data});

  @override
  State<EventDetails> createState() => _EventDetailsState();
}

class _EventDetailsState extends State<EventDetails> {
  bool isRSVPedEvent = false;
  String id = "";

  bool isUserPresent(List<dynamic> participants, String userId) {
    return participants.contains(userId);
  }

  @override
  void initState() {
    id = SavedData.getUserId();
    isRSVPedEvent = isUserPresent(widget.data.data["participants"], id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 300,
                    width: double.infinity,
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.3),
                        BlendMode.darken,
                      ),
                      child: Image.network(
                        "https://cloud.appwrite.io/v1/storage/buckets/67f566270008154b4a41/files/${widget.data.data["image"]}/view?project=67e1aaf2001421c1ae79",
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[800],
                            child: Center(
                              child: Icon(
                                Icons.broken_image,
                                size: 60,
                                color: Colors.white54,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back, size: 28, color: Colors.white),
                    ),
                  ),
                  Positioned(
                    bottom: 45,
                    left: 8,
                    child: Row(
                      children: [
                        Icon(Icons.calendar_month_outlined, size: 18, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          "${formatDate(widget.data.data["datetime"])}",
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        SizedBox(width: 14),
                        Icon(Icons.access_time_outlined, size: 18, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          "${formatTime(widget.data.data["datetime"])}",
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 8,
                    child: Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 18, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          "${widget.data.data["location"] ?? "Unknown"}",
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.data.data["name"] ?? "Untitled",
                            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Icon(Icons.share, color: Colors.white),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      widget.data.data["description"] ?? "",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "${widget.data.data["participants"].length} people are attending.",
                      style: TextStyle(color: kLightGreen, fontWeight: FontWeight.w500, fontSize: 16),
                    ),
                    SizedBox(height: 16),

                    // Special Guests
                    Text("Special Guests", style: sectionHeaderStyle()),
                    SizedBox(height: 4),
                    Text(
                      widget.data.data["guests"]?.toString().trim().isEmpty ?? true
                          ? "None"
                          : widget.data.data["guests"],
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 16),

                    // Sponsors
                    Text("Sponsors", style: sectionHeaderStyle()),
                    SizedBox(height: 4),
                    Text(
                      widget.data.data["sponsers"]?.toString().trim().isEmpty ?? true
                          ? "None"
                          : widget.data.data["sponsers"],
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 16),

                    // More Info
                    Text("More Info", style: sectionHeaderStyle()),
                    SizedBox(height: 4),
                    Text(
                      "Event Type: ${widget.data.data["isInPerson"] == true ? "In Person" : "Virtual"}",
                      style: TextStyle(color: Colors.white),
                    ),
                    Text(
                      "Time: ${formatTime(widget.data.data["datetime"])}",
                      style: TextStyle(color: Colors.white),
                    ),
                    Text(
                      "Location: ${widget.data.data["location"] ?? "Unknown"}",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        _launchUrl(
                            "https://www.google.com/maps/search/?api=1&query=${widget.data.data["location"]}");
                      },
                      icon: const Icon(Icons.map),
                      label: const Text("Open in Google Maps"),
                    ),
                    SizedBox(height: 16),

                    // RSVP Button
                    SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: MaterialButton(
                        color: kLightGreen,
                        onPressed: () {
                          if (isRSVPedEvent) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("You are attending this event.")),
                            );
                          } else {
                            rsvpEvent(widget.data.data["participants"], widget.data.$id).then((value) {
                              if (value) {
                                setState(() => isRSVPedEvent = true);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("RSVP Successful!")),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Something went wrong. Try again.")),
                                );
                              }
                            });
                          }
                        },
                        child: Text(
                          isRSVPedEvent ? "Attending Event" : "Attending Event",
                          style: TextStyle(
                              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  TextStyle sectionHeaderStyle() => TextStyle(
      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20);
}

Future<void> _launchUrl(String url) async {
  if (!await launchUrl(Uri.parse(url))) {
    throw Exception('Could not launch $url');
  }
}

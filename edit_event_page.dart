import 'dart:io';

import 'package:appwrite/appwrite.dart';
import 'package:event_management_app/constants/colors.dart';
import 'package:event_management_app/containers/custom_headtext.dart';
import 'package:event_management_app/containers/custom_inpot_form.dart';
import 'package:event_management_app/database.dart';
import 'package:event_management_app/saved_data.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../auth.dart';

class EditEventPage extends StatefulWidget {
  final String image, name, desc, loc, datetime, guests, sponsers, docID;
  final bool isInPerson;
  const EditEventPage({
    super.key,
    required this.image,
    required this.name,
    required this.desc,
    required this.loc,
    required this.datetime,
    required this.guests,
    required this.sponsers,
    required this.docID,
    required this.isInPerson,
  });

  @override
  State<EditEventPage> createState() => _EditEventPageState();
}

class _EditEventPageState extends State<EditEventPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  FilePickerResult? _filePickerResult;
  bool _isInPersonEvent = true;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _dateTimeController = TextEditingController();
  final TextEditingController _guestController = TextEditingController();
  final TextEditingController _sponsersController = TextEditingController();

  Storage storage = Storage(client);
  bool isUploading = false;
  String userId = "";

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    userId = SavedData.getUserId();
    _nameController.text = widget.name;
    _descController.text = widget.desc;
    _locationController.text = widget.loc;
    _dateTimeController.text = widget.datetime;
    _guestController.text = widget.guests;
    _sponsersController.text = widget.sponsers;
    _isInPersonEvent = widget.isInPerson;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        final DateTime selectedDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        setState(() {
          _dateTimeController.text = selectedDateTime.toString();
        });
      }
    }
  }

  void _openFilePicker() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    setState(() {
      _filePickerResult = result;
    });
  }

  Future<String> uploadEventImage() async {
    setState(() {
      isUploading = true;
    });
    try {
      if (_filePickerResult != null) {
        PlatformFile file = _filePickerResult!.files.first;
        final fileBytes = await File(file.path!).readAsBytes();
        final inputFile = InputFile.fromBytes(bytes: fileBytes, filename: file.name);

        final response = await storage.createFile(
          bucketId: '67f566270008154b4a41',
          fileId: ID.unique(),
          file: inputFile,
        );
        return response.$id;
      } else {
        throw Exception("No file selected");
      }
    } catch (e) {
      print("Upload failed: $e");
      rethrow;
    } finally {
      setState(() {
        isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 50),
            const CustomHeadText(text: "Edit Event"),
            const SizedBox(height: 25),
            GestureDetector(
              onTap: _openFilePicker,
              child: Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.3,
                decoration: BoxDecoration(
                  color: kLightGreen,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _filePickerResult != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(_filePickerResult!.files.first.path!),
                    fit: BoxFit.fill,
                  ),
                )
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    "https://cloud.appwrite.io/v1/storage/buckets/67f566270008154b4a41/files/${widget.image}/view?project=67e1aaf2001421c1ae79",
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            CustomInputForm(controller: _nameController, icon: Icons.event_outlined, label: "Event Name", hint: "Add Event Name"),
            const SizedBox(height: 8),
            CustomInputForm(controller: _descController, icon: Icons.description_outlined, label: "Description", hint: "Add Description", maxLines: 4),
            const SizedBox(height: 8),
            CustomInputForm(controller: _locationController, icon: Icons.location_on_outlined, label: "Location", hint: "Enter Location of Event"),
            const SizedBox(height: 8),
            CustomInputForm(controller: _dateTimeController, icon: Icons.date_range_outlined, label: "Date & Time", hint: "Pickup Date Time", readOnly: true, onTap: () => _selectDateTime(context)),
            const SizedBox(height: 8),
            CustomInputForm(controller: _guestController, icon: Icons.people_outlined, label: "Guests", hint: "Enter list of guests"),
            const SizedBox(height: 8),
            CustomInputForm(controller: _sponsersController, icon: Icons.attach_money_outlined, label: "Sponsers", hint: "Enter Sponsers"),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text("In Person Event", style: TextStyle(color: kLightGreen, fontSize: 20, fontWeight: FontWeight.w600)),
                const Spacer(),
                Switch(
                  activeColor: kLightGreen,
                  value: _isInPersonEvent,
                  onChanged: (value) {
                    setState(() {
                      _isInPersonEvent = value;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: MaterialButton(
                color: kLightGreen,
                onPressed: () async {
                  if (_nameController.text.isEmpty || _descController.text.isEmpty || _locationController.text.isEmpty || _dateTimeController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Event Name, Description, Location, Date & Time are required.")),
                    );
                    return;
                  }
                  try {
                    String imageId = widget.image;
                    if (_filePickerResult != null) {
                      imageId = await uploadEventImage();
                    }
                    await updateEvent(
                      _nameController.text,
                      _descController.text,
                      imageId,
                      _locationController.text,
                      _dateTimeController.text,
                      userId,
                      _isInPersonEvent,
                      _guestController.text,
                      _sponsersController.text,
                      widget.docID,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Event Updated!")));
                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Update failed: $e")));
                  }
                },
                child: const Text("Update Event", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 20)),
              ),
            ),
            const SizedBox(height: 12),
            const Text("Danger Zone", style: TextStyle(color: Color.fromARGB(255, 243, 138, 136), fontWeight: FontWeight.w600, fontSize: 20)),
            const SizedBox(height: 8),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: MaterialButton(
                color: const Color.fromARGB(255, 243, 138, 136),
                onPressed: () async {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text("Are you Sure ?", style: TextStyle(color: Colors.white)),
                      content: const Text("Your event will be deleted", style: TextStyle(color: Colors.white)),
                      actions: [
                        TextButton(
                          onPressed: () async {
                            try {
                              await deleteEvent(widget.docID);
                              await storage.deleteFile(bucketId: "67f566270008154b4a41", fileId: widget.image);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Event Deleted Successfully.")));
                              Navigator.pop(context);
                              Navigator.pop(context);
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Delete failed: $e")));
                            }
                          },
                          child: const Text("Yes"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("No"),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text("Delete Event", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 20)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:appwrite/appwrite.dart';
import 'package:event_management_app/constants/colors.dart';
import 'package:event_management_app/containers/custom_headtext.dart';
import 'package:event_management_app/containers/custom_inpot_form.dart';
import 'package:event_management_app/database.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:event_management_app/main.dart';
import 'package:timezone/timezone.dart' as tz;
import '../auth.dart';
import '../saved_data.dart';

class CreateEventPage extends StatefulWidget {
  const CreateEventPage({super.key});

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  FilePickerResult? _filePickerResult;
  bool _isInPersonEvent = true;
  Storage storage = Storage(client);
  bool isUploading = false;
  String userId = "";

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _dateTimeController = TextEditingController();
  final TextEditingController _guestController = TextEditingController();
  final TextEditingController _sponsersController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    userId = SavedData.getUserId();
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime? pickedDateTime = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (pickedDateTime != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        final DateTime selectedDateTime = DateTime(
          pickedDateTime.year,
          pickedDateTime.month,
          pickedDateTime.day,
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
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true, // Ensure bytes are loaded
    );
    setState(() {
      _filePickerResult = result;
    });
  }

  Future uploadEventImage() async {
    setState(() {
      isUploading = true;
    });
    try {
      if (_filePickerResult != null && _filePickerResult!.files.isNotEmpty) {
        PlatformFile file = _filePickerResult!.files.first;

        final fileBytes = file.bytes;
        if (fileBytes == null) {
          print("No file bytes available. Possibly running on unsupported platform.");
          return;
        }

        final inputFile = InputFile.fromBytes(
          bytes: fileBytes,
          filename: file.name,
        );

        final response = await storage.createFile(
          bucketId: '67f566270008154b4a41',
          fileId: ID.unique(),
          file: inputFile,
        );

        print(response.$id);
        return response.$id;
      } else {
        print("Something went wrong");
      }
    } catch (e) {
      print(e);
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
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              const SizedBox(height: 25),
              const CustomHeadText(text: "Create Event"),
              GestureDetector(
                onTap: _openFilePicker,
                child: Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * .3,
                  decoration: BoxDecoration(
                    color: kLightGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _filePickerResult != null &&
                      _filePickerResult!.files.first.bytes != null
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      _filePickerResult!.files.first.bytes!,
                      fit: BoxFit.cover,
                    ),
                  )
                      : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 42,
                        color: Colors.black,
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Add Event Image",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              CustomInputForm(
                controller: _nameController,
                icon: Icons.event_outlined,
                label: "Event Name",
                hint: "Add Event Name",
              ),
              const SizedBox(height: 8),
              CustomInputForm(
                maxLines: 4,
                controller: _descController,
                icon: Icons.description_outlined,
                label: "Description",
                hint: "Add Description",
              ),
              const SizedBox(height: 8),
              CustomInputForm(
                controller: _locationController,
                icon: Icons.location_on_outlined,
                label: "Location",
                hint: "Enter Location of Event",
              ),
              const SizedBox(height: 8),
              CustomInputForm(
                controller: _dateTimeController,
                icon: Icons.date_range_outlined,
                label: "Date & Time",
                hint: "Pickup Date Time",
                readOnly: true,
                onTap: () => _selectDateTime(context),
              ),
              const SizedBox(height: 8),
              CustomInputForm(
                controller: _guestController,
                icon: Icons.people_outlined,
                label: "Guests",
                hint: "Enter list of guests",
              ),
              const SizedBox(height: 8),
              CustomInputForm(
                controller: _sponsersController,
                icon: Icons.attach_money_outlined,
                label: "Sponsers",
                hint: "Enter Sponsers",
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text(
                    "In Person Event",
                    style: TextStyle(color: kLightGreen, fontSize: 20),
                  ),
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
              MaterialButton(
                onPressed: () {
                  if (_nameController.text == "" ||
                      _descController.text == "" ||
                      _locationController.text == "" ||
                      _dateTimeController.text == "") {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Event Name, Description, Location, and Date & Time are required.",
                        ),
                      ),
                    );
                  } else {
                    uploadEventImage().then((value) {
                      createEvent(
                        _nameController.text,
                        _descController.text,
                        value,
                        _locationController.text,
                        _dateTimeController.text,
                        userId,
                        _isInPersonEvent,
                        _guestController.text,
                        _sponsersController.text,
                      ).then((_) {
                        // Parse event time
                        final eventTime = DateTime.parse(_dateTimeController.text);

                        // Schedule notification
                        scheduleNotification(
                          DateTime.now().millisecondsSinceEpoch.remainder(100000), // unique ID
                          _nameController.text, // title
                          'Event starts soon at ${_locationController.text}', // body
                          tz.TZDateTime.from(eventTime, tz.getLocation('Asia/Dhaka')), // time
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Event Created and Notification Scheduled!")),
                        );
                        Navigator.pop(context);
                      });
                    });
                  }
                },
                child: const Text(
                  "Create New Event",
                  style: TextStyle(
                    color: kLightGreen,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

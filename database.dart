import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:event_management_app/saved_data.dart';
import 'auth.dart';

String databaseId = "67e4369b0005d0265cac";
final Databases databases = Databases(client);

// Save user data
Future<void> saveUserData(String name, String email, String userId) async {
  try {
    await databases.createDocument(
      databaseId: databaseId,
      collectionId: "67e436c70034fe5a1463",
      documentId: ID.unique(),
      data: {
        "name": name,
        "email": email,
        "userId": userId,
      },
    );
    print("Document Created");
  } on AppwriteException catch (e) {
    print("Error creating document: ${e.message}");
    // Optionally, show a user-friendly error message
  } catch (e) {
    print("An unexpected error occurred: $e");
  }
}

// Get user data from the database
Future<void> getUserData() async {
  final id = SavedData.getUserId();
  try {
    final data = await databases.listDocuments(
      databaseId: databaseId,
      collectionId: "67e436c70034fe5a1463",
      queries: [Query.equal("userId", id)],
    );

    if (data.documents.isNotEmpty) {
      final document = data.documents[0];
      final userData = document.data;

      if (userData.containsKey('name') && userData.containsKey('email')) {
        SavedData.saveUserName(userData['name']);
        SavedData.saveUserEmail(userData['email']);
        print(data);
      } else {
        print("User data missing 'name' or 'email' fields.");
      }
    } else {
      print("No user data found for ID: $id");
    }
  } on AppwriteException catch (e) {
    print("Error fetching user data: ${e.message}");
  } catch (e) {
    print("An unexpected error occurred: $e");
  }
}


Future<void> createEvent(
    String name,
    String desc,
    String image,
    String location,
    String datetime,
    String createdBy,
    bool isInPersonOrNot,
    String guest,
    String sponsers) async {
  return await databases
      .createDocument(
      databaseId: databaseId,
      collectionId: "67f571b40030a0ea25db",
      documentId: ID.unique(),
      data: {
        "name": name,
        "description": desc,
        "image": image,
        "location": location,
        "datetime": datetime,
        "createdBy": createdBy,
        "isInPerson": isInPersonOrNot,
        "guest": guest,
        "sponsors": sponsers
      })
      .then((value) => print("Event Created"))
      .catchError((e) => print(e));
}

// Read all Events
Future getAllEvents() async {
  try {
    final data = await databases.listDocuments(
        databaseId: databaseId, collectionId: "67f571b40030a0ea25db");
    return data.documents;
  } catch (e) {
    print(e);
  }
}


// rsvp an event

Future rsvpEvent(List participants, String documentId) async {
  final userId = SavedData.getUserId();
  participants.add(userId);
  try {
    await databases.updateDocument(
        databaseId: databaseId,
        collectionId: "67f571b40030a0ea25db",
        documentId: documentId,
        data: {"participants": participants});
    return true;
  } catch (e) {
    print(e);
    return false;
  }
}


// list all event created by the user

Future manageEvents() async {
  final userId = SavedData.getUserId();
  try {
    final data = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: "67f571b40030a0ea25db",
        queries: [Query.equal("createdBy", userId)]);
    return data.documents;
  } catch (e) {
    print(e);
  }
}

// update the edited event

Future<Document> updateEvent(
    String name,
    String desc,
    String image,
    String location,
    String datetime,
    String createdBy,
    bool isInPersonOrNot,
    String guest,
    String sponsers,
    String docID,
    ) async {
  try {
    final result = await databases.updateDocument(
      databaseId: databaseId,
      collectionId: "67f571b40030a0ea25db",
      documentId: docID,
      data: {
        "name": name,
        "description": desc,
        "image": image,
        "location": location,
        "datetime": datetime,
        "createdBy": createdBy,
        "isInPerson": isInPersonOrNot,
        "guest": guest,
        "sponsors": sponsers,
      },
    );
    print("Event Updated: ${result.data}");
    return result;
  } catch (e) {
    print("Update error: $e");
    rethrow;
  }
}



// deleting an event

Future deleteEvent(String docID) async {
  try {
    final response = await databases.deleteDocument(
        databaseId: databaseId,
        collectionId: "67f571b40030a0ea25db",
        documentId: docID);

    print(response);
  } catch (e) {
    print(e);
  }
}

Future getUpcomingEvents() async {
  try {
    final now = DateTime.now();
    final response = await databases.listDocuments(
      databaseId: databaseId,
      collectionId: "67f571b40030a0ea25db",
      queries: [
        Query.greaterThan("datetime", now),
      ],
    );

    return response.documents;
  } catch (e) {
    print(e);
    return []; // Handle errors appropriately in your application
  }
}

Future getPastEvents() async {
  try {
    final now = DateTime.now();
    final response = await databases.listDocuments(
      databaseId: databaseId,
      collectionId: "67f571b40030a0ea25db",
      queries: [
        Query.lessThan("datetime", now),
      ],
    );

    return response.documents;
  } catch (e) {
    print(e);
    return [];
  }
}
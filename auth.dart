import 'package:appwrite/appwrite.dart';
import 'package:event_management_app/database.dart';
import 'package:event_management_app/saved_data.dart';

Client client = Client()
    .setEndpoint('https://cloud.appwrite.io/v1')
    .setProject('67e1aaf2001421c1ae79');

Account account = Account(client);

Future<String> createUser(String name, String email, String password) async {
  try {
    final user = await account.create(
        userId: ID.unique(), email: email, password: password, name: name);
    saveUserData(name, email, user.$id);
    
    return "success";
  } on AppwriteException catch (e) {
    return e.message.toString();
  }
}

Future<bool> loginUser(String email, String password) async {
  try {
    final session = await account.createEmailPasswordSession(
      email: email,
      password: password,
    );

    print("Saved User ID: ${SavedData.getUserId()}");

    getUserData();

    // Corrected: Use session.userId instead of user.userId
    if (session.userId.isNotEmpty) {
      await SavedData.saveUserId(session.userId);
      return true;
    }
    return false;
  } on AppwriteException catch (e) {
    print('Login error: ${e.message}');
    return false;
  }
}

Future logoutUser() async {
  try {
    final sessions = await account.listSessions();
    if (sessions.sessions.isNotEmpty) {
      // Delete all sessions (or just the first one)
      for (final session in sessions.sessions) {
        await account.deleteSession(sessionId: session.$id);
      }
    }
  } on AppwriteException catch (e) {
    print('Logout error: ${e.message}');
    rethrow; // Optional: propagate the error if needed
  }
}

Future<bool> checkSessions() async {
  try {
    await account.get();
    return true;
  } on AppwriteException catch (e) {
    return false;
  }
}

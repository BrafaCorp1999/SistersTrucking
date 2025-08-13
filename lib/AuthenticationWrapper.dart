import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sisters_trucking/core/screens/home_screen.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/admin_dashboard.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/login_screen.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/user_dashboard.dart';
import 'package:sisters_trucking/screen/home_screen.dart';

class AuthenticationWrapper extends StatefulWidget {
  @override
  _AuthenticationWrapperState createState() => _AuthenticationWrapperState();
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class _AuthenticationWrapperState extends State<AuthenticationWrapper> {
  String type = "";

  @override
  void initState() {
    super.initState();

    var prefs = "";

    _getEmail();

    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null) {
        print("User signed in: ${user.uid}");
        setupToken(); // Setup token after user is confirmed signed in
      } else {
        print("User signed out.");
      }
    });

    _requestPermissions();
  }

  void _requestPermissions() {
    FirebaseMessaging.instance
        .requestPermission(
      sound: true,
      badge: true,
      alert: true,
    )
        .then((settings) {
      print("User granted permission: ${settings.authorizationStatus}");
    }).catchError((error) {
      print("Error requesting permissions: $error");
    });
  }

  void setupToken() {
    FirebaseMessaging.instance.getToken().then((token) {
      print("FCM Token Retrieved: $token");
      if (token != null) {
        String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
        if (userId.isNotEmpty) {
          saveTokenToDatabase(token, userId);
        } else {
          print("User ID is empty, cannot save FCM token.");
        }
      } else {
        print("Received null FCM token.");
      }
    }).catchError((error) {
      print("Error retrieving FCM token: $error");
    });

    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
      if (userId.isNotEmpty) {
        saveTokenToDatabase(token, userId);
      } else {
        print("User ID is empty on token refresh, cannot save FCM token.");
      }
    }).onError((error) {
      print("Error on token refresh: $error");
    });
  }

  void saveTokenToDatabase(String token, String userId) {
    FirebaseFirestore.instance
        .collection('clients')
        .doc(userId)
        .set({
          'fcmToken': token,
        }, SetOptions(merge: true))
        .then(
            (_) => print("FCM token updated in Firestore for user ID: $userId"))
        .catchError((error) =>
            print("Failed to update FCM token in Firestore: $error"));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        print("Auth state changed: ${snapshot.connectionState}");
        if (snapshot.connectionState == ConnectionState.active) {
          User? user = snapshot.data;
          if (user == null) {
            print("User is currently signed out.");
            return LoginScreen();
          } else {
            print("User is signed in: ${user.uid}");

            debugPrint("type_shared: " + type);

            if (type != "") {
              if (type == "admin") {
                return AdminDashboard();
              } else {
                return UserDashboard();
              }
            } else {
              return LoginScreen();
            }
          }
        } else {
          print("Waiting for authentication...");
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
      },
    );
  }

  void _getEmail() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      type =
          prefs.getString('type').toString(); // Almacenar el correo electrónico
    });
  }
}

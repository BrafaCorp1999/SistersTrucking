import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sisters_trucking/AuthenticationWrapper.dart';
import 'package:sisters_trucking/core/screens/home_screen.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/admin_dashboard.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/admin_screen.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/create_account_screee.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/create_account_screen2.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/login_screen.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/user_dashboard.dart';
import 'package:sisters_trucking/features/friends/presentation/screens/user_jobs.dart';
import 'package:sisters_trucking/features/friends/presentation/screens/user_list.dart';
import 'package:sisters_trucking/features/maps/ackground_location_service.dart';
import 'package:sisters_trucking/firebase_options.dart';
import 'package:sisters_trucking/screen/home_screen.dart';

import 'package:splashify/splashify.dart';
import 'package:workmanager/workmanager.dart';

Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initializeDateFormatting('es', null);
  await Workmanager().initialize(callbackDispatcher, isInDebugMode: false); // false en producción
  DartPluginRegistrant.ensureInitialized();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  runApp(ProviderScope(child: MyApp()));

}


Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Handling background message: ${message.messageId}");
  _handleMessage(message);
}

void _handleMessage(RemoteMessage message) {
  print("Message data: ${message.data}");
  if (message.data.containsKey('chatRoomId')) {
    print("Navigating to ChatScreen with chatRoomId: ${message.data['chatRoomId']}");
    _navigateToChatScreen(message.data['chatRoomId']);
  } else {
    print("No chatRoomId found in message data.");
  }
}

//se tiene que añadir después el ChatScreen intefaz

void _navigateToChatScreen(String chatRoomId) {
  if (navigatorKey.currentState?.context != null) {
    // navigatorKey.currentState!.push(MaterialPageRoute(
    //   builder: (context) => ChatScreen(chatRoomId: chatRoomId),
    // ));
    print("Navigation to ChatScreen initiated.");
  } else {

    print("Navigator context is not available, delaying navigation.");
    
    // Future.delayed(Duration(milliseconds: 500), () {
    //   navigatorKey.currentState!.push(MaterialPageRoute(
    //     builder: (context) => ChatScreen(chatRoomId: chatRoomId),
    //   ));
    // }
    // );

  }
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
       routes: {
        'welcome_screen': (context) => AuthenticationWrapper(),
        'registration_screen': (context) => CreateAccountScreen(),
        'login_screen': (context) => LoginScreen(),
        'home_screen': (context) => HomeScreen2(),
        'user-list': (context) => UserAccountsManagementScreen(),
        '/create-account': (context) => CreateAccountScreen(),
        '/create-account2': (context) => CreateAccountScreen2(),
        '/admin-screen': (context) => AdminScreen(),
        '/admin-dashboard': (context) => AdminDashboard(),
        '/user-dashboard': (context) => UserDashboard(),
        '/user-jobs': (context) => UserJobsManagementScreen(),
        '/ongoing-jlist': (context) => UserJobsManagementScreen()


      },
      home: Splashify(
        title: 'Sisters Trucking I',
        imagePath: 'assets/icon_app.png',
        navigateDuration: 3, // Navigate to the child widget after 3 seconds
        child: AuthenticationWrapper(), // Your main app screen widget
      ),
    );
  }
}

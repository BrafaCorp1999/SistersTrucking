import 'package:sisters_trucking/core/screens/profile_screen.dart';
// import 'package:sisters_trucking/features/friends/presentation/screens/friends_screen.dart';
// import 'package:sisters_trucking/features/posts/presentation/screens/posts_screen.dart';
// import 'package:sisters_trucking/features/posts/presentation/screens/videos_screen.dart';
import 'package:flutter/material.dart';

class Constants {
  // Default padding for screens
  static const defaultPadding = EdgeInsets.symmetric(
    horizontal: 15,
    vertical: 10,
  );

  // demo profile urls
  static const String maleProfilePic =
      'https://jeremyveldman.com/wp-content/uploads/2019/08/Generic-Profile-Pic.jpg';

  static const String profilePicBlank =
      'https://t3.ftcdn.net/jpg/05/16/27/58/240_F_516275801_f3Fsp17x6HQK0xQgDQEELoTuERO4SsWV.jpg';

  static List<Tab> getHomeScreenTabs(int index) {
    return [
      Tab(
        icon: Icon(
          index == 0 ? Icons.home : Icons.home_outlined,
          color: const Color.fromARGB(255, 2, 170, 160),
        ),
      ),
      Tab(
        icon: Icon(
          index == 1 ? Icons.group : Icons.group_outlined,
          color: const Color.fromARGB(255, 2, 170, 160),
        ),
      ),

      // Tab(
      //   icon: Icon(
      //     index == 2 ? Icons.smart_display : Icons.smart_display_outlined,
      //     color: const Color.fromARGB(255, 2, 170, 160),
      //   ),
      // ),

      Tab(
        icon: Image.asset(
          index == 2
              ? "assets/icons/farm_icon.png"
              : "assets/icons/farm_icon.png",
          color: const Color.fromARGB(255, 2, 170, 160),
        ),
      ),

      Tab(
        icon: Icon(
          index == 3 ? Icons.account_circle : Icons.account_circle_outlined,
          color: const Color.fromARGB(255, 2, 170, 160),
        ),
      ),
      Tab(
        icon: Icon(
          index == 5 ? Icons.density_medium : Icons.density_medium_outlined,
          color: const Color.fromARGB(255, 2, 170, 160),
        ),
      ),
    ];
  }

  static const List<Widget> screens = [
    // PostsScreen(),
    // FriendsScreen(),
    // VideosScreen(),
    ProfileScreen(),
    Center(
      child: Text('Empty Screen'),
    ),
  ];

  Constants._();
}

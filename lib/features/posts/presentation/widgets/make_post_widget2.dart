import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sisters_trucking/core/constants/firebaes_collection_names.dart';
import 'package:sisters_trucking/features/auth/models/user.dart';
import 'package:sisters_trucking/features/posts/presentation/screens/create_post_screen.dart';
import 'package:sisters_trucking/features/posts/presentation/widgets/round_profile_tile.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/core/constants/app_colors.dart';
import '/core/constants/constants.dart';

class FeedMakePostWidget2 extends StatelessWidget {
  FeedMakePostWidget2({
    Key? key,
    required this.nick,
    required this.photo,
  }) : super(key: key);

  final String nick;
  final String photo;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
        child: Container(
           color: const Color.fromARGB(255, 5, 96, 156),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(width: 25),

              Container(
                  width: 160, child: Image.asset("assets/icon_app.png")),
              SizedBox(width: 25),
              Container(
                height: 60,
                width: 60,
                child: CircleAvatar(
                    radius: 20, backgroundImage: NetworkImage(photo)),
              ),
              SizedBox(width: 15),
          
            ],
          ),
         
        ],
      ),
    )

        // GestureDetector(
        //   onTap: () {
        //     Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //           builder: (context) => CreatePostScreen(
        //                 filter: "all",
        //               )),
        //     );
        //   },
        //   child: Container(
        //     color: Colors.white,
        //     child: Padding(
        //       padding: const EdgeInsets.symmetric(
        //         vertical: 10,
        //       ),
        //       child: Row(
        //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //         children: [
        //           const RoundProfileTile(
        //             url: Constants.maleProfilePic,
        //           ),
        //           _buildPostTextField(),
        //           const Padding(
        //             padding: EdgeInsets.all(12.0),
        //             child: Icon(
        //               FontAwesomeIcons.solidImages,
        //               color: Colors.green,
        //             ),
        //           ),
        //         ],
        //       ),
        //     ),
        //   ),
        // ),
        );
  }

  _buildPostTextField() {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: AppColors.darkGreyColor),
        ),
        child: const Text('Publica un anuncio de trabajo'),
      ),
    );
  }
}

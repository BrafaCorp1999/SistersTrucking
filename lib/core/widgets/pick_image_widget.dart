import 'dart:io';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '/core/constants/constants.dart';

class PickImageWidget extends StatelessWidget {
  const PickImageWidget({
    super.key,
    required this.image,
  });

  final File? image;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.grey,
          width: 3,
        ),
      ),
      child: Stack(
        children: [
          image != null
              ? CircleAvatar(
                  radius: 50,
                  child: Image.asset("assets/placeholder_profile_picture.png"),
                //  backgroundImage: FileImage(image!),
                )
              : CircleAvatar(
                  radius: 50,
                  child: Image.asset("assets/placeholder_profile_picture.png"),
                  //backgroundImage: NetworkImage(Constants.maleProfilePic),
                ),
          const Positioned(
            bottom: 0,
            right: 0,
            child: FaIcon(
              FontAwesomeIcons.camera,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

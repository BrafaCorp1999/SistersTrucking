//import 'package:sisters_trucking/features/chat/presentation/screens/chat_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sisters_trucking/features/chat/presentation/screens/chat_screen.dart';
import 'package:sisters_trucking/features/friends/presentation/widgets/add_friend_button.dart';
import 'package:sisters_trucking/features/posts/presentation/widgets/icon_text_button.dart';

import '/core/constants/app_colors.dart';
import '/core/constants/constants.dart';

import '/core/screens/error_screen.dart';
import '/core/screens/loader.dart';
import '/core/widgets/round_button.dart';
import '/features/auth/providers/get_user_info_as_stream_by_id_provider.dart';
//import '/features/friends/presentation/widgets/add_friend_button.dart';
//import '/features/posts/presentation/widgets/icon_text_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({
    super.key,
    this.userId,
  });

  final String? userId;

  static const routeName = '/profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myUid = FirebaseAuth.instance.currentUser!.email;
    final uid = userId ?? myUid;
    final userInfo = ref.watch(getUserInfoAsStreamByIdProvider(uid!));

    return userInfo.when(
      data: (user) {
        return SafeArea(
          child: Scaffold(
            appBar: userId != myUid
                ? AppBar(
                    title: const Text('Perfil del Usuario'),
                  )
                : null,
            backgroundColor: const Color.fromARGB(235, 117, 7, 151),
            body: Padding(
              padding: Constants.defaultPadding,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage(user.profilePicUrl),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user.fullName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 21,
                        color: AppColors.whiteColor),
                  ),
                  const SizedBox(height: 20),
                  userId == myUid
                      ? _buildAddToStoryButton()
                      : AddFriendButton(
                          user: user,
                        ),
                  const SizedBox(height: 10),
                  RoundButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ChatScreen(userId: uid)));
                    },
                    label: 'Enviar Mensaje',
                    color: AppColors.whiteColor,
                    CircularProgressIndicator: null,
                  ),
                  const SizedBox(height: 20),
                  _buildProfileInfo(
                    email: user.email,
                    //gender: user.gender,
                    //birthday: user.birthDay,
                  ),
                ],
              ),
            ),
          ),
        );
      },
      error: (error, stackTrace) {
        return ErrorScreen(error: error.toString());
      },
      loading: () {
        return const Loader();
      },
    );
  }

  _buildAddToStoryButton() => RoundButton(
        onPressed: () {},
        label: 'Añadir una publicación',
        CircularProgressIndicator: null,
      );

  _buildProfileInfo({
    required String email,
    //required String gender,
    //required String birthday,
  }) =>
      Column(
        children: [
          //   IconTextButton(
          //     icon: gender == 'male' ? Icons.male : Icons.female,
          //     label: gender,
          //   ),
          // const SizedBox(height: 10),
          // IconTextButton(
          //   icon: Icons.cake,
          //   label: "Cumpleaños: ",
          // ),
          //   const SizedBox(height: 10),
          //   IconButton(
          //     icon: Icons.email,
          //     label: email,
          //   ),
        ],
      );
}

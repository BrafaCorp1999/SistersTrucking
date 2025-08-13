import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sisters_trucking/core/constants/app_colors.dart';
import 'package:sisters_trucking/core/widgets/round_button.dart';
import 'package:sisters_trucking/core/widgets/round_icon_button.dart';
import 'package:sisters_trucking/features/auth/providers/get_user_info_as_stream_by_id_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sisters_trucking/features/chat/presentation/screens/chat_screen.dart';

import '/core/screens/error_screen.dart';
import '/core/screens/loader.dart';
import '/core/screens/profile_screen.dart';

class FriendTile extends ConsumerWidget {
  const FriendTile({
    super.key,
    required this.userId,
  });

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint("user_friend_id2:" + userId);
    final userData = ref.watch(getUserInfoAsStreamByIdProvider(userId));
    return userData.when(
      data: (user) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {
              MaterialPageRoute(
                  builder: (context) => ChatScreen(userId: userId));
              // Navigator.of(context).pushNamed(
              //   ProfileScreen.routeName,
              //   arguments: userId,
              // );
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: NetworkImage(user.profilePicUrl),
                ),
                const SizedBox(width: 15),
                Text(
                  user.fullName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 50,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  ChatScreen(userId: userId)));
                    },
                    child: RoundIconButton(icon: FontAwesomeIcons.solidMessage),
                  ),
                ),
              ],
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
}

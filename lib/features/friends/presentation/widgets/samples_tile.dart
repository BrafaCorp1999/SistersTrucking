import 'package:audioplayers/audioplayers.dart';
import 'package:sisters_trucking/core/screens/error_screen.dart';
import 'package:sisters_trucking/core/screens/loader.dart';
import 'package:sisters_trucking/core/screens/profile_screen.dart';
import 'package:sisters_trucking/core/widgets/round_button.dart';
import 'package:sisters_trucking/features/auth/providers/get_user_info_as_stream_by_id_provider.dart';
import 'package:sisters_trucking/features/friends/providers/SamplesModel.dart';
import 'package:sisters_trucking/features/friends/providers/friend_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SamplesTile extends ConsumerWidget {
  const SamplesTile({
    super.key,
    required this.userId,
  });

  final SamplesModel userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    //final userData = ref.watch(getUserInfoAsStreamByIdProvider(userId));

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: InkWell(
              onTap: () {
                // Navigator.of(context).pushNamed(
                //   ProfileScreen.routeName,
                //   arguments: user.uid,
                // );
              },
              child: Container(
                  height: 30, width: 30, child: Icon(Icons.music_note_rounded)),
            ),
          ),
          const SizedBox(height: 15),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Musik " + userId.id,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      flex: 1,
                      child: InkWell(
                        onTap: () {
                          reproduceMusic(userId.url);
                        },
                        child: Container(
                            height: 30,
                            width: 30,
                            child: Icon(Icons.play_circle_filled_rounded)),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  void reproduceMusic(String url) async {
    AudioPlayer _audioPlayer = AudioPlayer();

    _audioPlayer.play(UrlSource(url));
  }
}

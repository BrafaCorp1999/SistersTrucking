import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sisters_trucking/core/constants/app_colors.dart';
import 'package:sisters_trucking/core/constants/constants.dart';
import 'package:sisters_trucking/core/screens/error_screen.dart';
import 'package:sisters_trucking/core/screens/loader.dart';
import 'package:sisters_trucking/core/widgets/round_button.dart';
import 'package:sisters_trucking/core/widgets/round_text_field.dart';
import 'package:sisters_trucking/features/auth/presentation/widgets/birthday_picker.dart';
import 'package:sisters_trucking/features/posts/presentation/widgets/make_post_widget.dart';
import 'package:sisters_trucking/features/posts/presentation/widgets/make_post_widget2.dart';
import 'package:sisters_trucking/features/posts/presentation/widgets/post_tile.dart';
import 'package:sisters_trucking/features/posts/providers/get_all_posts_provider.dart';
import 'package:sisters_trucking/utils/util.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeFragment extends StatelessWidget {
  HomeFragment({
    Key? key,
    required this.nick,
    required this.photo,
  }) : super(key: key);

  final String nick;
  final String photo;

  @override
  Widget build(BuildContext context) {
    debugPrint("nick_user: " + nick.toString());
    debugPrint("photo_user: " + photo.toString());

    return Container(
      color: const Color.fromARGB(255, 5, 96, 156),

      child: CustomScrollView(
        slivers: [
          FeedMakePostWidget2(nick: nick, photo: photo),
          const SliverToBoxAdapter(
            child: SizedBox(height: 8),
          ),
          //FeedMakePostWidget(),
          const SliverToBoxAdapter(
            child: SizedBox(height: 8),
          ),

          // Stories View

          //StoriesView(),
          const SliverToBoxAdapter(
            child: SizedBox(height: 8),
          ),

          // displays list of posts
          const PostsList(),
        ],
      ),
    );
  }
}

class PostsList extends ConsumerWidget {
  const PostsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(getAllPostsProvider);

    return posts.when(
      data: (postsList) {
        return SliverList.separated(
          itemCount: postsList.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final post = postsList.elementAt(index);
            return PostTile(post: post);
          },
        );
      },
      error: (error, stackTrace) {
        return SliverToBoxAdapter(
          child: ErrorScreen(error: error.toString()),
        );
      },
      loading: () {
        return const SliverToBoxAdapter(
          child: Loader(),
        );
      },
    );
  }
}

//  void getUser() async {
  //   final prefs = await SharedPreferences.getInstance();

  //   name_user = prefs.getString('email')!;

  //   DocumentSnapshot nannyDoc = await FirebaseFirestore.instance
  //       .collection('users')
  //       .doc(name_user)
  //       .get();
  //   if (nannyDoc.exists) {
  //     Map data = nannyDoc.data() as Map;

  //     userName = data["nickName"];
      
  //     //userName = nanny.fullName.split(' ')[0]; // Primer nombre
  //     //averageRating = nanny.clientRating.toDouble(); // Calificación del cliente
  //   }

  //   setState(() {});
  // }

  // void _signUp() {
  //   setState(() {
  //     showSpinner = false;
  //   });


  // }
//}

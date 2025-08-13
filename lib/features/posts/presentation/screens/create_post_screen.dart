import 'dart:io';

import 'package:sisters_trucking/core/constants/app_colors.dart';
import 'package:sisters_trucking/core/constants/constants.dart';
import 'package:sisters_trucking/core/utils/utils.dart';
import 'package:sisters_trucking/core/widgets/round_button.dart';
import 'package:sisters_trucking/features/posts/presentation/widgets/image_video_view.dart';
import 'package:sisters_trucking/features/posts/presentation/widgets/profile_info.dart';
import 'package:sisters_trucking/features/posts/providers/posts_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  CreatePostScreen({super.key, required this.filter});

  static const routeName = '/create-post';

  String filter;

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  late String filter;
  late final TextEditingController _postController;
  File? file;
  String fileType = 'image';
  bool isLoading = false;

  @override
  void initState() {
    _postController = TextEditingController();
    filter = widget.filter;
    super.initState();
  }

  @override
  void dispose() {
    _postController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: makePost,
            child: const Text('Publicar algo'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: Constants.defaultPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ProfileInfo(),
              // post text field
              TextField(
                controller: _postController,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Llena la información para publicar tu anuncio',
                  hintStyle: TextStyle(
                    fontSize: 16,
                    color: AppColors.darkGreyColor,
                  ),
                ),
                keyboardType: TextInputType.multiline,
                minLines: 1,
                maxLines: 10,
              ),
              const SizedBox(height: 20),
              // file != null
              //     ? ImageVideoView(
              //         file: file!,
              //         fileType: fileType,
              //       )
              //     : PickFileWidget(
              //         pickImage: () async {
              //           fileType = 'image';
              //           file = await pickImage();
              //           setState(() {});
              //         },
              //         pickVideo: () async {
              //           fileType = 'video';
              //           file = await pickVideo();
              //           setState(() {});
              //         },
              //       ),
              // const SizedBox(height: 20),
              isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : RoundButton(
                      onPressed: makePost,
                      label: 'Publicar',
                      CircularProgressIndicator: null,
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> makePost() async {
    setState(() => isLoading = true);

    await ref
        .read(postsProvider)
        .makePost(
            content: _postController.text,
            //file: file!,
            postType: fileType,
            filter: filter)
        .then((value) {
      Navigator.of(context).pop();
    }).catchError((e) {
      setState(() => isLoading = false);
      debugPrint("error_post: " + e.toString());
    });
    setState(() => isLoading = false);
  }
}

class PickFileWidget extends StatelessWidget {
  const PickFileWidget({
    super.key,
    required this.pickImage,
    required this.pickVideo,
  });

  final VoidCallback pickImage;
  final VoidCallback pickVideo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: pickImage,
          child: const Text('Seleecionar una imagen'),
        ),
        const Divider(),
        TextButton(
          onPressed: pickVideo,
          child: const Text('Seleccionar un video'),
        ),
      ],
    );
  }
}

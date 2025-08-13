import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sisters_trucking/core/constants/app_colors.dart';
import 'package:sisters_trucking/core/constants/constants.dart';
import 'package:sisters_trucking/core/utils/utils.dart';
import 'package:sisters_trucking/core/widgets/pick_image_widget.dart';
import 'package:sisters_trucking/core/widgets/round_button.dart';
import 'package:sisters_trucking/core/widgets/round_text_field.dart';
import 'package:sisters_trucking/features/auth/repository/auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class SettingFragment extends StatefulWidget {
  @override
  _SettingFragmentState createState() => new _SettingFragmentState();
}

class _SettingFragmentState extends State<SettingFragment> {
  late final TextEditingController _nickNameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _feelingController;

  bool isLoading = false;
  final AuthController _authController = AuthController();

  File? image;
  String nameUser = "";
  String nickName = "";
  String description = "";
  String feeeling = "";
  String profilePicture = "";
  File? file;
  String? downloadUrl;
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  bool showSpinner = true;

  @override
  void initState() {
    // TODO: implement initState

    _nickNameController = TextEditingController();
    _feelingController = TextEditingController();
    _descriptionController = TextEditingController();

    getInfoUser();

    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose

    _nickNameController.dispose();
    _feelingController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  void showAlert(QuickAlertType quickAlertType, String e) {
    QuickAlert.show(
      context: context,
      type: quickAlertType,
      title: "Cambios guardados",
      text: e,
      barrierDismissible: false,
      onConfirmBtnTap: () {
        setState(() {});

        Navigator.pop(context);
      },
    );
  }

  Future<void> _pickAndUploadImage(BuildContext context) async {
    var storageStatus = await Permission.storage.status;
    if (!storageStatus.isGranted) {
      await Permission.storage.request();
    }

    if (await Permission.storage.isGranted) {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
          source: ImageSource.gallery,
          maxHeight: 720,
          maxWidth: 720); // or ImageSource.camera

      if (pickedFile != null) {
        image = File(pickedFile.path);
        debugPrint("image_path" + image.toString());

//         String userId = FirebaseAuth.instance.currentUser!.uid;
//         String fileName =
//             'profile.jpg'; // or any other naming convention you prefer

//         final storageRef = FirebaseStorage.instance.ref();
//         final profilePicRef =
//             storageRef.child('profile_pictures/$userId/$fileName');

//         await profilePicRef.putFile(image!);
//         final String downloadUrl = await profilePicRef.getDownloadURL();

// setState(() {
//         profilePicture = downloadUrl;

// });

        //await _uploadImageToFirebase(imageFile);
      }
    } else {
      _showPermissionDeniedDialog(context);
    }
  }

  Future<void> _uploadImageToFirebase(File imageFile) async {
    try {
      String userId = FirebaseAuth.instance.currentUser!.uid;
      String fileName =
          'profile.jpg'; // or any other naming convention you prefer

      final storageRef = FirebaseStorage.instance.ref();
      final profilePicRef =
          storageRef.child('profile_pictures/$userId/$fileName');

      await profilePicRef.putFile(imageFile);
      final String downloadUrl = await profilePicRef.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(nameUser)
          .update({
        'url_foto_perfil': downloadUrl,
      });

      setState(() {
        profilePicture = downloadUrl;
      });
    } catch (e) {
      print('Error uploading image: $e');
    }
  }

  void _showPermissionDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Permiso de Almacenamiento requerido'),
        content: Text(
            'Este permiso es requerido para almacenar y actualizar una foto de perfil.'),
        actions: <Widget>[
          TextButton(
            child: Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return new Scaffold(
      backgroundColor: Color.fromARGB(255, 93, 10, 135),
      body: SingleChildScrollView(
        child: Padding(
          padding: Constants.defaultPadding,
          child: Form(
            //key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 10),

                Image.asset(
                  height: 120,
                  'assets/icon_logo2.png',
                  width: 200,
                ),

                Text(
                  "MI PERFIL",
                  style: TextStyle(color: Colors.white),
                ),

                SizedBox(height: 10),

                Stack(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage(profilePicture),
                    ),
                  ],
                ),

                PickFileWidget(
                  pickImage: () async {
                    file = await pickImage();
                    final fileUid = const Uuid().v1();
                    final path =
                        _storage.ref(_auth.currentUser!.uid).child(fileUid);
                    final taskSnapshot = await path.putFile(file!);
                    downloadUrl = await taskSnapshot.ref.getDownloadURL();

                    setState(() {
                      profilePicture = downloadUrl!;
                    });
                  },
                ),
                // GestureDetector(
                //   onTap: () async {
                //     image = await pickImage();
                //     setState(() {});
                //   },
                //   child: PickImageWidget(image: image),
                // ),

                // SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      "Cambiar Apodo",
                      style: TextStyle(
                          color: AppColors.blackColor,
                          fontWeight: FontWeight.bold),
                    )
                  ],
                ),
                SizedBox(height: 5),

                RoundTextField(
                  controller: _nickNameController,
                  hintText: nickName,
                  textInputAction: TextInputAction.next,
                  //  validator: validateName,
                ),

                const SizedBox(height: 15),

                Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                  Text(
                    "Editar Descripción",
                    style: TextStyle(
                        color: AppColors.blackColor,
                        fontWeight: FontWeight.bold),
                  )
                ]),
                const SizedBox(height: 5),

                RoundTextField(
                  controller: _descriptionController,
                  hintText: description,
                  textInputAction: TextInputAction.next,
                  //    validator: validateName,
                ),

                const SizedBox(height: 15),

                Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                  Text(
                    "Como me siento",
                    style: TextStyle(
                        color: AppColors.blackColor,
                        fontWeight: FontWeight.bold),
                  )
                ]),
                // First Name Text Field

                const SizedBox(height: 5),

                RoundTextField(
                  controller: _feelingController,
                  hintText: feeeling,
                  textInputAction: TextInputAction.next,
                  //    validator: validateName,
                ),

                const SizedBox(height: 15),
                // GenderPicker(
                //   gender: gender,
                //   onChanged: (value) {
                //     gender = value ?? 'Hombre';
                //     setState(() {});
                //   },
                // ),

                showSpinner
                    ? RoundButton(
                        onPressed: _updateUser,
                        label: 'GUARDAR',
                        CircularProgressIndicator: CircularProgressIndicator())
                    : CircularProgressIndicator(
                        backgroundColor: AppColors.darkGreenColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _updateUser() async {
    setState(() {
      showSpinner = false;
    });

    await _authController.updateClientDetailsToFirestore(
        nameUser,
        "",
        _nickNameController.text == "" ? nickName : _nickNameController.text,
        _descriptionController.text == ""
            ? description
            : _descriptionController.text,
        _feelingController.text == "" ? feeeling : _feelingController.text,
        downloadUrl!);

    debugPrint("data_saved!");

    showAlert(QuickAlertType.success,
        "Tus datos fueron guardados correactemente\nSe actualizará tu nueva información lo más pronto posible.");

    setState(() {
      profilePicture = downloadUrl!;
      showSpinner = true;
    });
  }

  Future<void> getInfoUser() async {
    final prefs = await SharedPreferences.getInstance();

    nameUser = prefs.getString('name_user')!;
    debugPrint("name_user_data: " + nameUser);

    DocumentSnapshot nannyDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(_authController.getCurrentUser()!.email ?? nameUser)
        .get();
    if (nannyDoc.exists) {
      Map data = nannyDoc.data() as Map;

      nickName = data["nickName"];
      description = data["description"];
      feeeling = data["feeling"];
      profilePicture = data["url_foto_perfil"];

      setState(() {});

      //userName = nanny.fullName.split(' ')[0]; // Primer nombre
      //averageRating = nanny.clientRating.toDouble(); // Calificación del cliente
    }

    setState(() {});
  }
}

class PickFileWidget extends StatelessWidget {
  const PickFileWidget({
    super.key,
    required this.pickImage,
  });

  final VoidCallback pickImage;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: pickImage,
          child: const Text(
            'Cambiar foto de perfil',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}

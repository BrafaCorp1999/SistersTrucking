import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sisters_trucking/core/constants/app_colors.dart';
import 'package:sisters_trucking/core/constants/constants.dart';
import 'package:sisters_trucking/core/screens/home_screen.dart';
import 'package:sisters_trucking/core/utils/utils.dart';
import 'package:sisters_trucking/core/widgets/pick_image_widget.dart';
import 'package:sisters_trucking/core/widgets/round_button.dart';
import 'package:sisters_trucking/core/widgets/round_text_field.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/login_screen.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/user_dashboard.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/verify.dart';
import 'package:sisters_trucking/features/auth/presentation/widgets/birthday_picker.dart';
import 'package:sisters_trucking/features/auth/presentation/widgets/gender_picker.dart';
import 'package:sisters_trucking/features/auth/providers/auth_provider.dart';
import 'package:sisters_trucking/features/auth/repository/auth.dart';
import 'package:sisters_trucking/features/auth/utils/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sisters_trucking/features/posts/repostiory/post_repository.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _formKey = GlobalKey<FormState>();

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  static const routeName = '/create-account';

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {

  File? image;
  DateTime? birthday;
  String gender = 'Hombre';
  bool isLoading = false;
  bool _emailError = false;
  bool _passwordError = false;

  bool _nameError = false;
  bool _phoneError = false;
  String? _generalError;

  bool _isPasswordVisible = false;
  //final ImagePicker _picker = ImagePicker();
  // controllers
  final AuthController _authController = AuthController();
  late final TextEditingController _fNameController;
  late final TextEditingController _lNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _passwordController;
  late final TextEditingController _passwordController2;
  late final TextEditingController _nameUser;
  late final TextEditingController _entity_individual;

  late final TextEditingController _business;
  late final TextEditingController _tax;
  late final TextEditingController _address;
  late final TextEditingController _city_state_zip;
  late final TextEditingController _nit_social;

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseStorage _firebaseStorage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late User user;

  final _auth = FirebaseAuth.instance;

  final auth = AuthController();

  bool showSpinner = true;

  void showAlert(QuickAlertType quickAlertType, String e) {
    QuickAlert.show(
        context: context,
        type: quickAlertType,
        title: "Error al Iniciar Sesión",
        text: e,
        barrierDismissible: false);
  }

  void showAlertRegister(QuickAlertType quickAlertType, String e) {
    QuickAlert.show(
        context: context,
        type: quickAlertType,
        title: "Error al Registrarse",
        text: e,
        barrierDismissible: false);
  }

  void showRegisterSuccesful(QuickAlertType quickAlertType, String e) {
    QuickAlert.show(
        context: context,
        type: quickAlertType,
        title: "Cuenta creada corectamente",
        text: e,
        barrierDismissible: false);
  }

  @override
  void initState() {
    _tax = TextEditingController();
    _entity_individual = TextEditingController();
    _business = TextEditingController();
    _address = TextEditingController();
    _city_state_zip = TextEditingController();
    _nit_social = TextEditingController();

    _phoneController = TextEditingController();
    _fNameController = TextEditingController();
    _lNameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _passwordController2 = TextEditingController();
    _nameUser = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _fNameController.dispose();
    _lNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordController2.dispose();
    _nameUser.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: Constants.defaultPadding,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // GestureDetector(
                //   onTap: () async {
                //     image = await pickImage();
                //     setState(() {});
                //   },
                //   child: PickImageWidget(image: image),
                // ),

                const SizedBox(height: 20),

                Image.asset(
                  height: 120,
                  'assets/icon_app.png',
                  width: 120,
                ),

                // First Name Text Field
                RoundTextField(
                  controller: _fNameController,
                  hintText: 'Names',
                  textInputAction: TextInputAction.next,
                  validator: validateName,
                ),

                const SizedBox(height: 15),
                // Last Name Text Field
                RoundTextField(
                  controller: _lNameController,
                  hintText: 'LastNames',
                  textInputAction: TextInputAction.next,
                  validator: validateName,
                ),

                const SizedBox(height: 15),
                

                RoundTextField(
                  controller: _nameUser,
                  hintText: 'User Name',
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 15),

                RoundTextField(
                  controller: _phoneController,
                  hintText: 'Phone Number',
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 15),
                // Phone number / email text field
                RoundTextField(
                  controller: _emailController,
                  hintText: 'Email',
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.emailAddress,
                  validator: validateEmail,
                ),
                const SizedBox(height: 20),
                // Password Text Field
                RoundTextField(
                  controller: _passwordController,
                  hintText: 'Password',
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.visiblePassword,
                  validator: validatePassword,
                  isPassword: true,
                ),
                const SizedBox(height: 15),
                RoundTextField(
                  controller: _passwordController2,
                  hintText: 'Repeat Password',
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.visiblePassword,
                  validator: validatePassword,
                  isPassword: true,
                ),

                const SizedBox(height: 20),

                Divider(
                  color: Colors.black,
                  thickness: 4,
                ),

                Text(
                  "FORM W-9 INFO",
                  style: TextStyle(
                      fontSize: 18,
                      color: Colors.black,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                RoundTextField(
                  controller: _entity_individual,
                  hintText: 'Name of entity/individual.',
                  textInputAction: TextInputAction.done,
                  
            
                ),
                const SizedBox(height: 20),
                RoundTextField(
                  controller: _business,
                  hintText:
                      'Business name/disregarded entity name',
                  textInputAction: TextInputAction.done,
                  
                
                ),
                const SizedBox(height: 20),
                RoundTextField(
                  controller: _tax,
                  hintText: 'Federal tax classification',
                  textInputAction: TextInputAction.done,
                  
             
                ),
                const SizedBox(height: 20),
                RoundTextField(
                  controller: _address,
                  hintText:
                      ' Address (number, street, and apt. or suite number.).',
                  textInputAction: TextInputAction.done,
                  
             
                ),
                const SizedBox(height: 20),
                RoundTextField(
                  controller: _city_state_zip,
                  hintText: 'City, state, and ZIP code',
                  textInputAction: TextInputAction.done,
                  
     
                ),
                const SizedBox(height: 20),

                RoundTextField(
                  controller: _nit_social,
                  hintText:
                      'Taxpayer Identification Number (TIN) - Social Security Number',
                  textInputAction: TextInputAction.done,
       
                ),
                const SizedBox(height: 20),

                showSpinner
                    ? RoundButton(
                        onPressed: _signUp,
                        label: 'CREATE ACCOUNT',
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

  Future<void> _saveEmailToSharedPreferences(String email) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('email', email);
  }

  _signUp() async {
    final prefs = await SharedPreferences.getInstance();

    bool isValidEmail =
        RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9._%-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$")
            .hasMatch(_emailController.text);

    bool isSamePassword;
    isSamePassword = _passwordController.text == _passwordController2.text;

    setState(() {
      _emailError = _emailController.text.isEmpty || !isValidEmail;
      _passwordError = _passwordController.text.isEmpty;

      showSpinner = false;
    });

    if (!_emailError && !_passwordError && isSamePassword == true) {
      try {
        final user = await auth.registerWithEmailAndPassword(
            _emailController.text, _passwordController.text);

        if (user != null) {
          log("user created succesfully");

          await _authController.saveClientDetailsToFirestore(
               "corp",
              _emailController.text,
              "" + _fNameController.text + " " + _lNameController.text + "",
              _passwordController.text,
              _phoneController.text,
              "https://firebasestorage.googleapis.com/v0/b/musikme-d7fd7.appspot.com/o/profile_pictures%2Fplaceholder_profile_picture.png?alt=media&token=ed4bcd51-586d-4e9d-ba5d-7bc3d163706c",
              _nameUser.text,         
              _auth.currentUser!.uid,
              _entity_individual.text,
              _business.text,
              _tax.text,
              _address.text,
              _city_state_zip.text,
              _nit_social.text);

          await prefs.setString('name_user', _emailController.text);

          Navigator.of(context).push(MaterialPageRoute(builder: (context) => UserDashboard()));
        } else {
          showAlertRegister(QuickAlertType.error,
              "El correo electronico ya existe o fue creado en otra cuenta.\nPor favor, revisa tus credenciales y vuelve a intentarlo.");

          setState(() {
            showSpinner = true;
          });
        }
      } on FirebaseAuthException catch (e) {
        showAlertRegister(QuickAlertType.error,
            "El correo ya existe o fue creado en otra cuenta.\nPor favor, revisa tus credenciales y vuelve a intentarlo.");

        setState(() {
          _generalError = e.message;
          showSpinner = true;
        });
      }
    } else {
      showAlertRegister(QuickAlertType.error,
          "Algunos de tus datos no son válidos.\nPor favor, revisa tus datos y vuelve a intentarlo. Consejo: Las cotraseñas deben coincidir. El email tiene que ser válido");
      setState(() {
        showSpinner = true;
      });
    }
  }

  goHomeScreen(BuildContext context) =>
      Navigator.pushNamed(context, "home_screen");
}

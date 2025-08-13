import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/admin_screen.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/create_account_screen2.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/user_dashboard.dart';
import 'package:sisters_trucking/features/auth/repository/auth.dart';
import 'package:sisters_trucking/core/constants/app_colors.dart';
import 'package:sisters_trucking/core/screens/home_screen.dart';

import 'package:sisters_trucking/features/auth/providers/auth_provider.dart';
import 'package:sisters_trucking/features/auth/repository/auth.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import '/core/constants/constants.dart';
import '/core/widgets/round_button.dart';
import '/core/widgets/round_text_field.dart';
import '/features/auth/utils/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

import 'create_account_screee.dart';

final _formKey = GlobalKey<FormState>();

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController _authController = AuthController();

  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  bool isLoading = false;
  bool _nameUser = false;
  bool _passwordError = false;
  String? _authErrorMessage;

  final _auth = FirebaseAuth.instance;
  bool showSpinner = true;

  void showAlert(QuickAlertType quickAlertType, String e) {
    QuickAlert.show(
        context: context,
        type: quickAlertType,
        title: "Error al Iniciar Sesión",
        text: e,
        barrierDismissible: false);
  }

  @override
  void initState() {
    super.initState();

    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  void _storeEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'userEmail', email); // Almacenar el correo electrónico
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _nameUser = _emailController.text.isEmpty;
      _passwordError = _passwordController.text.isEmpty;
      _authErrorMessage = null;
      showSpinner = false;
    });

    if (!_nameUser && !_passwordError) {
      try {
        final user = await _auth.signInWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim());
            
        if (user != null) {
          _storeEmail(_emailController
              .text); // Store the email after a successful login
          showSpinner = true;

          prefs.setString('email', _emailController.text);

          Navigator.of(context)
              .push(MaterialPageRoute(builder: (context) => UserDashboard()));
        }
      } on FirebaseAuthException catch (e) {
        showAlert(QuickAlertType.error,
            "El correo electrónico y/o la contraseña son incorrectos.\nPor favor, revisa tus credenciales, tu conexión a Internet y vuelve a intentarlo.");

        setState(() {
          showSpinner = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: Padding(
        padding: Constants.defaultPadding,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const SizedBox(height: 25),
              Image.asset(
                height: 150,
                'assets/icon_app.png',
                width: 150,
              ),
              SizedBox(height: 30),
              Center(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      RoundTextField(
                        controller: _emailController,
                        hintText: 'Email',

                        //keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: validateEmail,
                      ),
                      const SizedBox(height: 15),
                      RoundTextField(
                        controller: _passwordController,
                        hintText: 'Password',
                        keyboardType: TextInputType.visiblePassword,
                        textInputAction: TextInputAction.done,
                        isPassword: true,
                        validator: validatePassword,
                      ),
                      const SizedBox(height: 15),
                      showSpinner
                          ? RoundButton(
                              onPressed: login,
                              label: 'LOGIN',
                              CircularProgressIndicator:
                                  CircularProgressIndicator())
                          : CircularProgressIndicator(
                              backgroundColor: AppColors.darkGreenColor),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              Column(
                children: [
                  // const SizedBox(height: 15),
                  //    const Text(
                  //       'Olvidaste tu contraseña?',
                  //       style: TextStyle(fontSize: 18),
                  //     ),
                  const SizedBox(height: 15),
                  RoundButton(
                    onPressed: () {
                                 showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text('Tipo de Registro'),
                                        content:
                                            setupAlertDialoadContainer2(),
                                      );
                                    });
             
                    },
                    label: 'REGISTER',
                    color: Color.fromARGB(255, 7, 99, 128),
                    CircularProgressIndicator: null,
                  ),
                  const SizedBox(height: 25),

                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        AdminScreen.routeName,
                      );
                    },
                    child: Text("Login as Admin?",
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 20,
                            decoration: TextDecoration.underline,
                            decorationThickness: 2,
                            letterSpacing: 2)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget setupAlertDialoadContainer2() {
    return Container(
      height: 350,
      width: 600,
      child: Column(
        children: [
          SizedBox(height: 25),
          RoundButton(
              onPressed: () {

                  Navigator.of(context).pushNamed(
                        CreateAccountScreen2.routeName,
                      );
              },
              label: "Driver",
              CircularProgressIndicator: CircularProgressIndicator),
        
          SizedBox(height: 25),
          
          RoundButton(
              onPressed: () {

               Navigator.of(context).pushNamed(
                        CreateAccountScreen.routeName,
                      );

              },
              label: "Form-W9",
              CircularProgressIndicator: CircularProgressIndicator)
        ],
      ),
    );
  }
}

class MyStatelessWidget extends StatelessWidget {
  const MyStatelessWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        // set up the buttons
        Widget cancelButton = TextButton(
          child: Text("Cancel"),
          onPressed: () => Navigator.pop(context, 'Cancel'),
        );
        Widget continueButton = TextButton(
          child: Text("Ok"),
          onPressed: () => Navigator.pop(context, 'Ok'),
        );
        showDialog<String>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('AlertDialog Title'),
            content: const Text('AlertDialog description'),
            actions: <Widget>[
              cancelButton,
              continueButton,
            ],
          ),
        ).then((value) => print(value));
      },
      child: const Text('Show Dialog'),
    );
  }
}

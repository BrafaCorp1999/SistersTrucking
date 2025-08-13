import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/admin_dashboard.dart';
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

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  static const routeName = '/admin-screen';

  @override
  State<AdminScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<AdminScreen> {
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
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    super.initState();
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
    // bool isValidEmail =
    //     RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9._%-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$")
    //         .hasMatch(_emailController.text);
    setState(() {
      _nameUser = _emailController.text.isEmpty;
      _passwordError = _passwordController.text.isEmpty;
      _authErrorMessage = null;
      showSpinner = false;
    });

    if (!_nameUser && !_passwordError) {
      if (_emailController.text.trim() == "admin1@gmail.com") {
        var collection = FirebaseFirestore.instance.collection('admins');
        var docSnapshot = await collection.doc('admin1@gmail.com').get();
        if (docSnapshot.exists) {
          Map<String, dynamic> data = docSnapshot.data()!;

          // You can then retrieve the value from the Map like this:
          var password = data['password'];

          if (_passwordController.text == password) {

           await _auth.signInWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim());
    
    prefs.setString('email', _emailController.text);
    prefs.setString('type', "admin");

            Navigator.of(context).pushNamed(AdminDashboard.routeName);
          } else {
            QuickAlert.show(
                context: context,
                type: QuickAlertType.error,
                title: "Error al Iniciar Sesión",
                text: "La constraseña es incorrecta, revisa tus credenciales",
                barrierDismissible: false);

            setState(() {
            showSpinner = true;  
            });    
            
          }
        }

      } else if (_emailController.text == "admin2@gmail.com") {
        var collection = FirebaseFirestore.instance.collection('admins');
        var docSnapshot = await collection.doc('admin1@gmail.com').get();
        if (docSnapshot.exists) {
          Map<String, dynamic> data = docSnapshot.data()!;

          // You can then retrieve the value from the Map like this:
          var password = data['password'];
        
 if (_passwordController.text == password) {

 await _auth.signInWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim());
    
    prefs.setString('email', _emailController.text);
    prefs.setString('type', "admin");

          Navigator.of(context).pushNamed(
            AdminDashboard.routeName,
          );
        } else {
          QuickAlert.show(
              context: context,
              type: QuickAlertType.error,
              title: "Error al Iniciar Sesión",
              text: "La constraseña es incorrecta, revisa tus credenciales",
              barrierDismissible: false);
         setState(() {
            showSpinner = true;  
            });  
        }

        }

      } else {
        QuickAlert.show(
            context: context,
            type: QuickAlertType.error,
            title: "Error al Iniciar Sesión",
            text:
                "No existe esa cuenta para administrador en la base de datos, verifíquelo o contáctese con soporte.",
            barrierDismissible: false);
        setState(() {
            showSpinner = true;  
            });  
      }
    } else {
      QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: "No se pudo Iniciar Sesión",
          text: "Debes llenar todos los campos y revisar los datos",
          barrierDismissible: false);
    setState(() {
            showSpinner = true;  
            });  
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
              const SizedBox(height: 45),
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
                              label: 'LOGIN ADMIN',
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
                  const SizedBox(height: 15),
                ],
              ),
            ],
          ),
        ),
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

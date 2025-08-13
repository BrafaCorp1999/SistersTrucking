import 'package:flutter/material.dart';
import 'package:sisters_trucking/core/screens/home_screen.dart';
import 'package:sisters_trucking/features/auth/repository/auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VerifyPage extends StatefulWidget {
  @override
  _VerifPageState createState() => _VerifPageState();
}

class _VerifPageState extends State<VerifyPage> {
  final AuthController _authController = AuthController();
  bool _checkFailed = false;

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Color(0xFF262626), // Dark background
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/empty_icon.png',
                width: screenWidth * 0.3,
              ),
              SizedBox(height: 40),
              Text(
                "Verificación de correo electrónico",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFFF9EB7), // Pink color
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              Text(
                "Hemos enviado un enlace de verificación a tu correo electrónico. Por favor, verifica tu correo y haz clic en el enlace proporcionado. Luego, vuelve aquí y presiona el botón de abajo.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFFFFFFF), // White color for text
                  fontSize: 18,
                ),
              ),
              SizedBox(height: 40),
              ElevatedButton(
                onPressed: () async {
                  try {
                    bool isVerified = await _authController.isEmailVerified();
                    if (isVerified) {
                      final SharedPreferences sharedPreferences =
                          await SharedPreferences.getInstance();
                      sharedPreferences.setString("user", "true");
                      sharedPreferences.setString("password", "true");

                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => HomeScreen()));
                    } else {
                      setState(() {
                        _checkFailed = true;
                      });
                    }
                  } catch (e) {
                    print('Error al verificar: $e');
                    setState(() {
                      _checkFailed = true;
                    });
                  }
                },
                child: Text('Ya he verificado',
                    style: TextStyle(color: Color(0xFF262626))), // Dark text
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFFF9EB7)), // Pink button
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await _authController.sendEmailVerification();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Enlace de verificación reenviado!')));
                  } catch (e) {
                    print('Error al reenviar el correo: $e');
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(
                            'Error al reenviar el enlace. Por favor, inténtalo de nuevo.')));
                  }
                },
                child: Text('Reenviar enlace',
                    style: TextStyle(color: Color(0xFF262626))), // Dark text
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFFF9EB7)), // Pink button
              ),
              if (_checkFailed)
                Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: Text(
                    "Aún no se ha verificado la cuenta. Por favor, verifica tu correo y haz clic en el enlace proporcionado.",
                    style: TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sisters_trucking/utils/navigation_router.dart';

class RegistrationScreen extends StatefulWidget {
  @override
  _RegistrationScreenState createState() => new _RegistrationScreenState();
}

String email = "";
String password = "";

class _RegistrationScreenState extends State<RegistrationScreen> {
  @override
  Widget build(BuildContext context) {
    return new Scaffold(
      appBar: new AppBar(
        backgroundColor: const Color.fromARGB(235, 117, 7, 151),
        title: new Text('FORMULARIO DE REGISTRO',
            style: TextStyle(color: Colors.white, fontSize: 17)),
      ),
      body: new Container(
          padding: new EdgeInsets.all(20.0),
          child: new Form(
            child: new ListView(
              children: <Widget>[
                new Container(
                    padding: new EdgeInsets.all(20.0),
                    child: new Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Image.asset(
                          "assets/icon_app.jpeg",
                          height: 150.0,
                          width: 150.0,
                        ),
                      ],
                    )),
                new Container(
                    padding: const EdgeInsets.only(top: 10.0),
                    child: new TextFormField(
                        keyboardType: TextInputType
                            .text, // Use email input type for emails.
                        decoration: new InputDecoration(
                          hintText: 'Nombre de Usuario',
                          icon: new Icon(Icons.person),
                        ))),
                new Container(
                    padding: const EdgeInsets.only(top: 10.0),
                    child: new TextFormField(
                        keyboardType: TextInputType
                            .emailAddress, // Use email input type for emails.
                        decoration: new InputDecoration(
                            hintText: 'Correo Electrónico',
                            icon: new Icon(Icons.email)))),
                new Container(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: new TextFormField(
                      obscureText: true, // Use secure text for passwords.
                      decoration: new InputDecoration(
                          hintText: 'Contraseña', icon: new Icon(Icons.lock))),
                ),
                new Container(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: new TextFormField(
                      obscureText: true, // Use secure text for passwords.
                      decoration: new InputDecoration(
                          hintText: 'Confirmar Contraseña',
                          icon: new Icon(Icons.lock))),
                ),
                new Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    new Container(
                      height: 50.0,
                      width: 210.0,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 40.0),
                      child: ElevatedButton(
                        child: new Text(
                          'REGISTRARSE',
                          style: new TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.black),
                        onPressed: () {
                          NavigationRouter.switchToHome(context);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )),
    );
  }

  _performLogin() {
    NavigationRouter.switchToHome(context);
  }

  _navigateRegistration() {
    NavigationRouter.switchToRegistration(context);
  }
}

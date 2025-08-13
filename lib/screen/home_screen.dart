import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sisters_trucking/core/constants/firebaes_collection_names.dart';
import 'package:sisters_trucking/core/widgets/round_icon_button.dart';
import 'package:sisters_trucking/features/auth/models/user.dart';
import 'package:sisters_trucking/features/auth/presentation/screens/login_screen.dart';
import 'package:sisters_trucking/features/auth/repository/auth.dart';
import 'package:sisters_trucking/features/friends/presentation/screens/friends_screen.dart';
import 'package:sisters_trucking/screen/fragment/about_us_fragment.dart';
import 'package:sisters_trucking/screen/fragment/contact_us_fragment.dart';
import 'package:sisters_trucking/screen/fragment/home_fragment.dart';
import 'package:sisters_trucking/screen/fragment/samples_screen';
import 'package:sisters_trucking/screen/fragment/setting_fragment.dart';
import 'package:sisters_trucking/utils/util.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DrawerItem {
  String title;
  IconData icon;
  DrawerItem(this.title, this.icon);
}

class HomeScreen2 extends StatefulWidget {
  final drawerItems = [
    new DrawerItem("Home", Icons.home),
    new DrawerItem("Mi Perfil", Icons.account_circle_rounded),
    new DrawerItem("Acerca de Nosotros", Icons.info_outline),
    new DrawerItem("Amigos", Icons.group),
    //new DrawerItem("Mis Samples", Icons.music_video_rounded)
  ];
  @override
  _HomeScreenState2 createState() => new _HomeScreenState2();
}

class _HomeScreenState2 extends State<HomeScreen2> {
  int _selectedIndex = 0;
  String? name_user;
  String nick = "";
  String photo = "";
  UserModel us = UserModel(
      fullName: "",
      email: "",
      password: "",
      profilePicUrl: "",
      uid: "",
      nickName: "",
      friends: [],
      sentRequests: [],
      receivedRequests: []);
  @override
  void initState() {
    // TODO: implement initState

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var drawerOptions = <Widget>[];
    for (var i = 0; i < widget.drawerItems.length; i++) {
      var d = widget.drawerItems[i];
      drawerOptions.add(new Column(
        children: <Widget>[
          new ListTile(
            leading: new Icon(d.icon, color: const Color.fromARGB(255, 5, 96, 156),),
            title: new Text(d.title,
                style: new TextStyle(
                    color: const Color.fromARGB(255, 5, 96, 156),

                    fontWeight: FontWeight.bold)),
            selected: i == _selectedIndex,
            onTap: () => _onSelectItem(i),
          ),
          new Divider(
                       color: const Color.fromARGB(255, 5, 96, 156),

            height: 2.0,
          )
        ],
      ));
    }
    return new Scaffold(
        appBar: new AppBar(
          title: new Text(widget.drawerItems[_selectedIndex].title),
          elevation:
              defaultTargetPlatform == TargetPlatform.android ? 5.0 : 0.0,
          actions: [
            _buildMessengerWidget(),
          ],
        ),
        drawer: new Drawer(
          child: new ListView(
            children: <Widget>[
              new UserAccountsDrawerHeader(
                accountName: new Text(Util.userName),
                accountEmail: new Text(Util.emailId),
                decoration: BoxDecoration(
                             color: const Color.fromARGB(255, 5, 96, 156),

                ),
                currentAccountPicture: CircleAvatar(
                    maxRadius: 24.0,
                    backgroundColor: Colors.transparent,
                    child: new Center(
                      child: new Image.asset(
                        "assets/icon_app.png",
                        height: 200.0,
                        width: 200.0,
                      ),
                    )
                    // backgroundImage: new Image.network(src),
                    ),
              ),
              new Column(children: drawerOptions),
              /*  new ListTile(
              title: new Text(
                  "Home",
                   style: new TextStyle(
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.bold
                ),
              ),
              leading: new Icon(Icons.home,color: Colors.deepPurple,),
              selected: true,
             // onTap: ()=>Navigator.of(context).pop(),
              onTap: ()=>NavigationRouter.switchToProfile(context),
            ),
            new Divider(
              color: Colors.deepPurple,
              height: 2.0,
            ),
            new ListTile(
              title: new Text(
                  "Profile",
                   style: new TextStyle(
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.bold
                ),
              ),
              leading: new Icon(Icons.person,color: Colors.deepPurple,),
            ),
            new Divider(
              color: Colors.deepPurple,
              height: 2.0,
            ),
            new ListTile(
              title: new Text(
                  "Setting",
                   style: new TextStyle(
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.bold
                ),
              ),
              leading: new Icon(Icons.settings,color: Colors.deepPurple,),
            ),
            new Divider(
              color: Colors.deepPurple,
              height: 2.0,
            ),
            new ListTile(
              title: new Text(
                'Activity',
                style: new TextStyle(
                  color: Colors.deepPurple,
                  fontWeight: FontWeight.bold
                ),
              ),
              leading: new Icon(Icons.print,color: Colors.deepPurple,),
            )*/
            ],
          ),
        ),
        body: FutureBuilder<List<String>>(
            future: getUser(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {}

              nick = snapshot.data![0];
              photo = snapshot.data![1];

              return _setDrawerItemWidget(_selectedIndex);
            }));
  }

  _setDrawerItemWidget(int pos) {
    switch (pos) {
      case 0:
        return new HomeFragment(nick: nick, photo: photo);
      //case 1:
        //return new SettingFragment();
      //case 2:
        //return new AboutUsFragment();
      //case 3:
        //return new FriendsScreen();
      //case 4:
        //return new SamplesScreen();

      //default:
      //  return new Text("Error");
    }
  }

  _onSelectItem(int index) {
    setState(() => _selectedIndex = index);
    Navigator.of(context).pop(); // close the drawer
  }

  Widget _buildMessengerWidget() => InkWell(
        onTap: () {
          //Navigator.of(context).pushNamed(ChatsScreen.routeName);

          AuthController _authController = AuthController();

          _authController.signOut();

          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => LoginScreen()),
          );
        },
        child: const RoundIconButton(
          icon: FontAwesomeIcons.doorClosed,
        ),
      );

  Future<List<String>> getUser() async {
    List<String> list = [];

    final prefs = await SharedPreferences.getInstance();

    name_user = prefs.getString('name_user')!;

    debugPrint("name_user2: " + name_user!);

    try {
      await FirebaseFirestore.instance
          .collection(FirebaseCollectionNames.users)
          .doc(name_user)
          .get()
          .then((userData) {
        final user3 = UserModel.fromMap(userData.data()!);

        list.add(user3.nickName);
        list.add(user3.profilePicUrl);

        debugPrint("user_list: " + list.length.toString());

        return list;
      });
    } catch (e) {
      print(e.toString());
    }

    return list;

    //userName = nanny.fullName.split(' ')[0]; // Primer nombre
    //averageRating = nanny.clientRating.toDouble(); // Calificación del cliente
  }

  // }
}

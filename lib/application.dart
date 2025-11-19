import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'navigations/e_routes.dart';


class Application extends StatelessWidget {
  const Application({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      routes: {
        ERoute.MAIN.route: (context) => ERoute.MAIN.screen,
        ERoute.HOME.route:(context) => ERoute.HOME.screen
      },
    );
  }
}
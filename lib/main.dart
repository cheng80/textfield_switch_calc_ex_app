//import 'package:butten_text_app/home.dart';
import 'package:flutter/material.dart';
import 'package:textfield_switch_calc_ex_app/home_v3.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
      ),
      home: const HomeV3(),
    );
  }
}
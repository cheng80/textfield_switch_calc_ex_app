//main.dart
import 'package:flutter/material.dart';
import 'package:textfield_switch_calc_ex_app/View/first_page.dart';
import 'package:textfield_switch_calc_ex_app/View/second_page.dart';
import 'package:textfield_switch_calc_ex_app/home_v3.dart';

//import 'package:프로젝트명/home.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'text_01_ex 과제',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false, // 우측 상단 디버그 배너 제거
      // home: const Home(), // home.dart 파일의 Home 위젯을 첫 화면으로 설정
      
      //home: const Home(), 대신
      initialRoute: '/', //처음 화면 지정
      routes: {
        '/' : (context) => HomeV3(),
        '/1st' : (context) {
          return FirstPage();
        },
        '/2st' : (context) => SecondPage(),
      },
      
    );
  }
}
import 'package:flutter/material.dart';

class SecondPage extends StatefulWidget {
  const SecondPage({super.key});

  @override
  State<SecondPage> createState() => _SecondPageState();
}

class _SecondPageState extends State<SecondPage> {
  //Property
  //late 는 초기화를 나중으로 미룸
  late bool isStateBool;

  @override
  void initState() {
    super.initState();
    isStateBool = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("First Page"),
        backgroundColor: Colors.red,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: ()=>buttonChange(), 
              child: Text("버튼을 누르세요"),
            ),
            
             Text("버튼 상태 :  $isStateBool"),
             
          ],
        ),
      ),
    );
  }


  //--------Functions ------------
  buttonChange()
  {
      isStateBool = ! isStateBool;

     //state 갱신
     setState(() {});
  }
  //------------------------------
}
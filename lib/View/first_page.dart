import 'package:flutter/material.dart';

class FirstPage extends StatefulWidget {
  const FirstPage({super.key});

  @override
  State<FirstPage> createState() => _FirstPageState();
}

class _FirstPageState extends State<FirstPage> {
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